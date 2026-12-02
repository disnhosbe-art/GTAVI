import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gta6compa/ads/ad_banner.dart';
import 'package:gta6compa/ads/ads_manager.dart';
import 'package:gta6compa/core/theme.dart';
import 'package:gta6compa/data/catalog_data.dart';

Color _tabColor(CatalogTab tab) => switch (tab) {
  CatalogTab.characters => AppColors.pink,
  CatalogTab.cars => AppColors.orange,
  CatalogTab.weapons => AppColors.keyB,
};

/// Kay7ell s-sf7a dyal details (m3a l-ad)
Future<void> _openDetail(
    BuildContext context,
    List<CatalogItem> items,
    int index,
    CatalogTab tab,
    ) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  var opened = false;

  void go() {
    if (opened || !navigator.mounted) return;
    opened = true;
    navigator.push(
      MaterialPageRoute(builder: (_) => _DetailScreen(items, index, tab)),
    );
  }

  try {
    await AdsManager.instance.openWithAd(context, go);
  } catch (e, s) {
    debugPrint('Ad error: $e\n$s');
    go();
  }
}

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return DefaultTabController(
      length: CatalogTab.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'CATALOG',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 3),
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            indicator: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(16),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Colors.white,
            unselectedLabelColor: p.textDim,
            dividerColor: Colors.transparent,
            tabs: [
              for (final tab in CatalogTab.values)
                Tab(icon: Icon(tab.icon), text: tab.label),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final tab in CatalogTab.values) _CatalogGrid(tab),
          ],
        ),
      ),
    );
  }
}

class _CatalogGrid extends StatefulWidget {
  final CatalogTab tab;

  const _CatalogGrid(this.tab);

  @override
  State<_CatalogGrid> createState() => _CatalogGridState();
}

class _CatalogGridState extends State<_CatalogGrid>
    with AutomaticKeepAliveClientMixin {
  late final Future<List<CatalogItem>> _future = loadCatalog(widget.tab);

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tab = widget.tab;

    return FutureBuilder<List<CatalogItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const <CatalogItem>[];
        if (items.isEmpty) {
          return const Center(child: Text('Nothing here yet'));
        }

        return GridView.builder(
          key: PageStorageKey(tab),
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, kNavClearance),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: tab == CatalogTab.characters ? 0.7 : 0.95,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) => _CatalogCard(
            item: items[i],
            tab: tab,
            onTap: () => _openDetail(context, items, i, tab),
          ),
        );
      },
    );
  }
}

class _CatalogCard extends StatelessWidget {
  final CatalogItem item;
  final CatalogTab tab;
  final VoidCallback onTap;

  const _CatalogCard({
    required this.item,
    required this.tab,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _tabColor(tab);
    final isCharacter = tab == CatalogTab.characters;
    final radius = BorderRadius.circular(24);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withAlpha(60), color.withAlpha(180)],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(60),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: isCharacter
                  ? EdgeInsets.zero
                  : const EdgeInsets.fromLTRB(8, 12, 8, 54),
              child: _ItemImage(
                item,
                tab,
                fit: isCharacter ? BoxFit.cover : BoxFit.contain,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            PositionedDirectional(
              start: 12,
              end: 10,
              bottom: 10,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.gradient,
                    ),
                    child: const Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 19),
                  ),
                ],
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemImage extends StatelessWidget {
  final CatalogItem item;
  final CatalogTab tab;
  final BoxFit fit;

  const _ItemImage(this.item, this.tab, {required this.fit});

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: Icon(tab.icon, size: 56, color: Colors.grey),
    );
    final path = item.image;
    if (path == null || path.isEmpty) return placeholder;

    if (path.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: path,
        fit: fit,
        alignment: Alignment.topCenter,
        errorWidget: (_, __, ___) => placeholder,
      );
    }

    return Image.asset(
      path,
      fit: fit,
      alignment: Alignment.topCenter,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}

// ───────────────────────── DETAILS ─────────────────────────

class _DetailScreen extends StatelessWidget {
  final List<CatalogItem> items;
  final int index;
  final CatalogTab tab;

  const _DetailScreen(this.items, this.index, this.tab);

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final color = _tabColor(tab);
    final item = items[index];
    final size = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final description = item.description.isNotEmpty
        ? item.description
        : '${item.title} is part of the ${tab.label} collection.';

    return Scaffold(
      body: Stack(
        children: [
          ValueListenableBuilder<double>(
            valueListenable: adHeight,
            builder: (context, h, _) => ListView(
              padding: EdgeInsets.only(
                  bottom: safe.bottom + kNavClearance + h + 16),
              children: [
                Container(
                  height: size.height * 0.52,
                  padding: EdgeInsets.only(top: safe.top + 12),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(36)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [color.withAlpha(40), color.withAlpha(150)],
                    ),
                  ),
                  child: InteractiveViewer(
                    child: _ItemImage(item, tab, fit: BoxFit.contain),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Chip(
                        avatar: Icon(tab.icon, color: color, size: 18),
                        label: Text(
                            '${tab.label}  •  ${index + 1}/${items.length}'),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        description,
                        style: TextStyle(
                            fontSize: 16, height: 1.6, color: p.textSoft),
                      ),
                      if (item.mission.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Card(
                          child: ListTile(
                            leading: Icon(Icons.flag_rounded, color: color),
                            title: const Text('First mission'),
                            subtitle: Text(item.mission),
                          ),
                        ),
                      ],
                      if (items.length > 1) ...[
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: color,
                              padding:
                              const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: () => _openDetail(context, items,
                                (index + 1) % items.length, tab),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Next'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            top: safe.top + 10,
            start: 16,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.gradient,
              ),
              child: IconButton(
                color: Colors.white,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}