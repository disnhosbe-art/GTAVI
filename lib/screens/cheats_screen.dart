import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../ads/ad_banner.dart';
import '../ads/ads_manager.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/cheats_data.dart';
import '../data/gta_games.dart';
import '../widgets/cheat_card.dart';
import '../widgets/game_selector.dart';
import '../widgets/user_cheats.dart';
import 'add_cheat_screen.dart';

class CheatsScreen extends StatefulWidget {
  const CheatsScreen({super.key});

  @override
  State<CheatsScreen> createState() => _CheatsScreenState();
}

class _CheatsScreenState extends State<CheatsScreen> {
  ConsolePlatform _platform = ConsolePlatform.xbox;
  GtaGame _game = GtaGame.vi;
  bool _searching = false;
  String _query = '';

  final _scroll = ScrollController();
  List<UserCheat> _userCheats = [];
  bool _showTop = false;
  late final Future<void> _loading;

  @override
  void initState() {
    super.initState();
    _loading = _loadUserCheats();
    _scroll.addListener(() {
      final show = _scroll.offset > 250;
      if (show != _showTop) setState(() => _showTop = show);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadUserCheats() async {
    final saved = await UserCheatStore.load();
    if (mounted) setState(() => _userCheats = saved);
  }

  void _toTop() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic);
  }

  void _selectGame(GtaGame game) {
    if (game == _game) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _game = game);
  }

  /// Ad (every other tap), then the add-code page
  Future<void> _addCheat() async {
    var opened = false;

    Future<void> go() async {
      if (opened || !mounted) return;
      opened = true;
      await _openAddPage();
    }

    try {
      await AdsManager.instance.openWithAd(context, go);
    } catch (e, s) {
      debugPrint('Ad error: $e\n$s');
      await go();
    }
  }

  Future<void> _openAddPage() async {
    final cheat = await openAddCheatScreen(context, _platform, game: _game);
    if (cheat == null) return;
    await _loading; // never overwrite codes that are still loading
    if (!mounted) return;
    setState(() {
      _userCheats = [cheat, ..._userCheats];
      _platform = cheat.platform;
      _searching = false;
      _query = '';
    });
    await UserCheatStore.save(_userCheats);
    _toTop();
  }

  Future<void> _replaceCheat(UserCheat updated) async {
    setState(() => _userCheats = [
      for (final c in _userCheats) c.id == updated.id ? updated : c,
    ]);
    await UserCheatStore.save(_userCheats);
  }

  Future<void> _editCheat(UserCheat cheat) async {
    final updated = await openAddCheatScreen(
      context,
      cheat.platform,
      existing: cheat,
    );
    if (updated == null || !mounted) return;
    setState(() => _platform = updated.platform);
    await _replaceCheat(updated);
  }

  Future<void> _deleteCheat(UserCheat cheat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(context.tr('Delete this code?')),
        content: Text(cheat.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(context.tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(context.tr('Delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() =>
    _userCheats = _userCheats.where((c) => c.id != cheat.id).toList());
    await UserCheatStore.save(_userCheats);
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    final q = _query.trim().toLowerCase();
    final list = cheats
        .where((c) =>
    c.name.toLowerCase().contains(q) ||
        context.tr(c.name).toLowerCase().contains(q))
        .toList();
    final mine = _userCheats
        .where((c) =>
    c.game == _game &&
        c.platform == _platform &&
        c.name.toLowerCase().contains(q))
        .toList()
    // Favorites first
      ..sort((a, b) => (b.favorite ? 1 : 0) - (a.favorite ? 1 : 0));
    final isVi = _game == GtaGame.vi;
    final gta5 = gta5Cheats
        .where((c) =>
    c.name.toLowerCase().contains(q) ||
        context.tr(c.name).toLowerCase().contains(q))
        .toList();
    final gameCount = isVi ? list.length : gta5.length;

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: context.tr('Search cheats...'),
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
        )
            : Text(context.tr('Cheats')),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          // Game selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: GameSelector(selected: _game, onChanged: _selectGame),
          ),
          // Platform selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: _PlatformButton(
                    icon: const FaIcon(FontAwesomeIcons.xbox),
                    label: 'Xbox',
                    selected: _platform == ConsolePlatform.xbox,
                    onTap: () =>
                        setState(() => _platform = ConsolePlatform.xbox),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PlatformButton(
                    icon: const FaIcon(FontAwesomeIcons.playstation),
                    label: 'PS5',
                    selected: _platform == ConsolePlatform.ps5,
                    onTap: () =>
                        setState(() => _platform = ConsolePlatform.ps5),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PlatformButton(
                    icon: const FaIcon(FontAwesomeIcons.windows),
                    label: context.tr('PC - Coming Soon'),
                  ),
                ),
              ],
            ),
          ),
          // Add-a-code button (top)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _AddCodeButton(
              label: context.tr('Add a code'),
              onTap: _addCheat,
            ),
          ),
          // Instructions
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withAlpha(20),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withAlpha(60)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr(isVi
                        ? 'Open the phone (D-pad Up), hold the shoulder buttons shown, then enter the directions. Cheats unlock after finishing the story, and using them disables saving and trophies.'
                        : 'Enter the buttons quickly while playing GTA V story mode. Cheats block achievements and trophies, so save your game first.'),
                    style: TextStyle(
                        color: p.textDim, fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          // Cheats list
          Expanded(
            child: Stack(
              children: [
                if (gameCount == 0 && mine.isEmpty)
                  Center(
                    child:
                    Icon(Icons.search_off, size: 56, color: p.textDim),
                  )
                else
                  ValueListenableBuilder<double>(
                    valueListenable: adHeight,
                    builder: (context, h, _) => Scrollbar(
                      controller: _scroll,
                      child: ListView.builder(
                        controller: _scroll,
                        physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics()),
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        // Extra space so the nav bar never hides the last code
                        padding: EdgeInsets.fromLTRB(
                            16, 4, 16, kNavClearance + h + 24),
                        itemCount: mine.length + gameCount,
                        itemBuilder: (_, i) {
                          if (i < mine.length) {
                            return UserCheatCard(
                              key: ValueKey(mine[i].id),
                              cheat: mine[i],
                              onDelete: () => _deleteCheat(mine[i]),
                              onEdit: () => _editCheat(mine[i]),
                              onFavorite: () => _replaceCheat(
                                  mine[i].withFavorite(!mine[i].favorite)),
                            );
                          }
                          final index = i - mine.length;
                          if (isVi) {
                            return CheatCard(
                                cheat: list[index], platform: _platform);
                          }
                          return Gta5CheatCard(
                            key: ValueKey(gta5[index].name),
                            cheat: gta5[index],
                            platform: _platform,
                          );
                        },
                      ),
                    ),
                  ),
                // Scroll-to-top button
                ValueListenableBuilder<double>(
                  valueListenable: adHeight,
                  builder: (context, h, child) => PositionedDirectional(
                    end: 16,
                    bottom: kNavClearance + h + 16,
                    child: child!,
                  ),
                  child: AnimatedScale(
                    scale: _showTop && gameCount + mine.length > 0 ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: FloatingActionButton.small(
                      heroTag: 'cheats_top',
                      onPressed: _toTop,
                      child: const Icon(Icons.keyboard_arrow_up_rounded),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddCodeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AddCodeButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.pink.withAlpha(90),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_circle_rounded,
                  color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformButton extends StatelessWidget {
  const _PlatformButton({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final Widget icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap; // null = disabled

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.onPrimary : p.textDim;
    final radius = BorderRadius.circular(16);

    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        height: 54,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : p.textDim.withAlpha(20),
          borderRadius: radius,
          border: Border.all(
            color: selected ? scheme.primary : p.textDim.withAlpha(50),
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withAlpha(selected ? 90 : 0),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconTheme(
                    data: IconThemeData(color: color, size: 20),
                    child: icon,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}