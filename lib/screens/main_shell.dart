import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ads/ad_banner.dart';
import '../ads/app_open_manager.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import 'catalog_screen.dart';
import 'cheats_screen.dart';
import 'map_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const List<_NavItem> _items = [
    _NavItem(Icons.sports_esports_rounded, 'Home'),
    _NavItem(Icons.directions_car_filled_rounded, 'Characters and vehicles'),
    _NavItem(Icons.map_rounded, 'Map'),
    _NavItem(Icons.settings_rounded, 'Settings'),
  ];

  int _index = 0;

  late final List<Widget> _screens = [
    const CheatsScreen(),
    const CatalogScreen(),
    const MapScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // When MainShell opens: show the banner + App Open ads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showAds.value = true;
      AppOpenManager.instance.onMainOpened();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Screens: full size. The banner floats above the nav bar
          // (placed in main.dart), so no extra padding here.
          Positioned.fill(
            child: IndexedStack(
              index: _index,
              children: _screens,
            ),
          ),

          // The floating nav bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                child: _FloatingNav(
                  items: _items,
                  index: _index,
                  onTap: (i) => setState(() => _index = i),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem(this.icon, this.label);
}

class _FloatingNav extends StatefulWidget {
  final List<_NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  const _FloatingNav({
    required this.items,
    required this.index,
    required this.onTap,
  });

  @override
  State<_FloatingNav> createState() => _FloatingNavState();
}

class _FloatingNavState extends State<_FloatingNav>
    with TickerProviderStateMixin {
  static const double _height = 72;
  static const double _pillSize = 50;

  // Slides the pill from one tab to another
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );

  // Continuous "breathing" of the selected tab
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat(reverse: true);

  late double _fromLead = widget.index.toDouble();
  late double _fromTrail = widget.index.toDouble();
  late double _to = widget.index.toDouble();

  // The front edge moves faster than the back edge: stretch effect
  double get _lead => lerpDouble(
      _fromLead, _to, Curves.easeOutCubic.transform(_move.value))!;

  double get _trail => lerpDouble(
      _fromTrail, _to, Curves.easeInOutCubic.transform(_move.value))!;

  @override
  void didUpdateWidget(_FloatingNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      // Start from the current position, even mid-animation
      final lead = _lead;
      final trail = _trail;
      _fromLead = lead;
      _fromTrail = trail;
      _to = widget.index.toDouble();
      _move.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final radius = BorderRadius.circular(28);

    // Shadow removed: it showed as a dark rectangle under the bar
    return SizedBox(
      height: _height,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              color: p.nav.withOpacity(0.88),
              borderRadius: radius,
              border: Border.all(color: p.text.withOpacity(0.10)),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final itemWidth = box.maxWidth / widget.items.length;

                return Stack(
                  children: [
                    AnimatedBuilder(
                      animation: Listenable.merge([_move, _pulse]),
                      builder: (context, _) {
                        final a = math.min(_lead, _trail);
                        final b = math.max(_lead, _trail);
                        final stretch = math.min(b - a, 1.0);
                        final height = _pillSize - stretch * 12;
                        final glow = Curves.easeInOut.transform(_pulse.value);

                        return PositionedDirectional(
                          start: a * itemWidth + (itemWidth - _pillSize) / 2,
                          top: (box.maxHeight - height) / 2,
                          width: (b - a) * itemWidth + _pillSize,
                          height: height,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppColors.gradient,
                              borderRadius: BorderRadius.circular(height / 2),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.pink
                                      .withOpacity(0.30 + glow * 0.25),
                                  blurRadius: 14 + glow * 14,
                                  spreadRadius: glow * 2,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned.fill(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < widget.items.length; i++)
                            Expanded(
                              child: _NavButton(
                                item: widget.items[i],
                                selected: i == widget.index,
                                pulse: _pulse,
                                onTap: () => widget.onTap(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  final _NavItem item;
  final bool selected;
  final Animation<double> pulse;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.selected,
    required this.pulse,
    required this.onTap,
  });

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton>
    with SingleTickerProviderStateMixin {
  // Plays on every tap: jump, wiggle and ripple
  late final AnimationController _tap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  bool _pressed = false;

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    _tap.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: context.tr(widget.item.label),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _pressed ? 0.82 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedBuilder(
            animation: Listenable.merge([_tap, widget.pulse]),
            builder: (context, _) {
              final t = _tap.value;
              final jump = math.sin(t * math.pi);
              final wiggle = math.sin(t * math.pi * 4) * (1 - t) * 0.30;
              final float = widget.selected
                  ? Curves.easeInOut.transform(widget.pulse.value) * 3 - 1.5
                  : 0.0;

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Ripple ring (always in the tree so the icon keeps its state)
                  Transform.scale(
                    scale: 0.6 + Curves.easeOut.transform(t) * 0.8,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.pink.withOpacity(
                              _tap.isAnimating ? (1 - t) * 0.8 : 0),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, float - jump * 6),
                    child: Transform.rotate(
                      angle: wiggle,
                      child: Transform.scale(
                        scale: 1 + jump * 0.25,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: widget.selected ? 1 : 0),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          builder: (context, s, _) => Icon(
                            widget.item.icon,
                            size: 23 + s * 3,
                            color: Color.lerp(p.textDim, Colors.white, s),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}