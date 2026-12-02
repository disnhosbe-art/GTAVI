import 'package:flutter/material.dart';

import '../ads/ad_banner.dart';
import '../core/theme.dart';

/// أنيميشن الدخول للصفحات
class ProTransitions extends PageTransitionsBuilder {
  const ProTransitions();

  @override
  Widget buildTransitions<T>(
      PageRoute<T> route,
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
      ) {
    final curve = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(curve),
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(curve),
          child: child,
        ),
      ),
    );
  }
}

/// كل عنصر كيطلع من بعد اللي قبلو
class FadeIn extends StatelessWidget {
  final int order;
  final Widget child;

  const FadeIn({super.key, this.order = 0, required this.child});

  @override
  Widget build(BuildContext context) {
    final step = order.clamp(0, 8);
    final total = 450 + step * 70;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(step * 70 / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 24),
          child: child,
        ),
      ),
    );
  }
}

/// الشكل العام ديال الصفحة
class ProPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> children;

  const ProPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: AppColors.pink,
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            clipBehavior: Clip.antiAlias,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                  start: 56, bottom: 16, end: 16),
              title: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800),
              ),
              background: DecoratedBox(
                decoration: const BoxDecoration(gradient: AppColors.gradient),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: -20,
                      top: 20,
                      child: Icon(icon,
                          size: 160, color: Colors.white.withOpacity(0.18)),
                    ),
                    PositionedDirectional(
                      start: 56,
                      end: 100,
                      bottom: 56,
                      child: Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ValueListenableBuilder<double>(
            valueListenable: adHeight,
            builder: (context, h, _) => SliverPadding(
              // بلاصة للبانر باش ما يغطيش المحتوى
              padding: EdgeInsets.fromLTRB(
                  16, 20, 16, safeBottom + kNavClearance + h + 16),
              sliver: SliverList.separated(
                itemCount: children.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => FadeIn(order: i, child: children[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// كارطة زوينة
class ProCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final VoidCallback? onTap;

  const ProCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Material(
      color: p.nav,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.text.withOpacity(0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            color: p.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(text, style: TextStyle(color: p.textDim)),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: p.textDim),
            ],
          ),
        ),
      ),
    );
  }
}