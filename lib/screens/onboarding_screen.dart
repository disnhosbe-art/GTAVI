
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_image.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/gradient_button.dart';
import 'main_shell.dart';

class _Bullet {
  final IconData icon;
  final Color color;
  final String text;

  const _Bullet(this.icon, this.color, this.text);
}

class _Page {
  final String image;
  final String title;
  final String subtitle;
  final List<_Bullet> bullets;

  const _Page(
      this.image,
      this.title,
      this.subtitle,
      this.bullets,
      );
}

const _pages = [
  _Page(
    'assets/onboarding_1.png',
    'Welcome to\nGTA VI Companion',
    'Get everything you need:',
    [
      _Bullet(
        Icons.videogame_asset_rounded,
        AppColors.pink,
        'Cheats & Unlockables',
      ),
      _Bullet(
        Icons.map_rounded,
        AppColors.orange,
        'Interactive Map',
      ),
      _Bullet(
        Icons.auto_awesome_rounded,
        AppColors.purple,
        'And more...',
      ),
    ],
  ),
  _Page(
    'assets/onboarding_2.png',
    'Cheats & Unlockables',
    'Know every code:',
    [
      _Bullet(
        Icons.sports_esports_rounded,
        AppColors.pink,
        'Xbox and PS5 button combos',
      ),
      _Bullet(
        Icons.lock_open_rounded,
        AppColors.orange,
        'Unlock requirements',
      ),
      _Bullet(
        Icons.verified_rounded,
        AppColors.purple,
        'Confirmed or not found yet',
      ),
    ],
  ),
  _Page(
    'assets/onboarding_3.png',
    'Explore Leonida',
    'One map for everything:',
    [
      _Bullet(
        Icons.storefront_rounded,
        AppColors.pink,
        'Weapons shops and car dealers',
      ),
      _Bullet(
        Icons.home_work_rounded,
        AppColors.orange,
        'Safehouses, missions, stores',
      ),
      _Bullet(
        Icons.visibility_rounded,
        AppColors.purple,
        'What is inside every place',
      ),
    ],
  ),
];

// PAGE TRANSITION STYLE
enum PageStyle {
  cube,
  depth,
  flip,
  fade,
}

const PageStyle _fx = PageStyle.cube;

// ONBOARDING SCREEN
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();

  int _page = 0;

  void _finish() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const MainShell(),
      ),
    );
  }

  void _next() {
    if (_page == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p0 = Pal.of(context);
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (i) {
              setState(() => _page = i);
            },
            itemBuilder: (_, i) {
              final p = _pages[i];

              return _PageFx(
                index: i,
                controller: _controller,
                style: _fx,
                child: Column(
                  children: [
                    // ANIMATED IMAGE
                    Expanded(
                      flex: 5,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _FloatingHeroImage(
                            asset: p.image,
                          ),

                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [
                                  0.0,
                                  0.55,
                                  1.0,
                                ],
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  bg,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // PAGE CONTENT
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          24,
                          0,
                          24,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            _Reveal(
                              delay: 0,
                              child: Text(
                                context.tr(p.title),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            _Reveal(
                              delay: 1,
                              child: Text(
                                context.tr(p.subtitle),
                                style: TextStyle(
                                  fontSize: 15,
                                  color: p0.textSoft,
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            for (var j = 0;
                            j < p.bullets.length;
                            j++)
                              _Reveal(
                                delay: 2 + j,
                                child: _BulletRow(
                                  bullet: p.bullets[j],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // BOTTOM BUTTON AND INDICATOR
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GradientButton(
                    label: context.tr(
                      isLast ? 'Get Started' : 'Next',
                    ),
                    icon: Icons.arrow_forward_rounded,
                    onTap: _next,
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                          (i) => AnimatedContainer(
                        duration:
                        const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        width: i == _page ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius:
                          BorderRadius.circular(8),
                          color: i == _page
                              ? AppColors.pink
                              : p0.textDim.withOpacity(0.4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // SKIP BUTTON
          Positioned(
            top: 0,
            right: 16,
            child: SafeArea(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: isLast ? 0 : 1,
                child: IgnorePointer(
                  ignoring: isLast,
                  child: TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.black45,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(
                          color: Colors.white24,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('Skip'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_double_arrow_right_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// FLOATING + ZOOM + 3D IMAGE ANIMATION
class _FloatingHeroImage extends StatefulWidget {
  final String asset;

  const _FloatingHeroImage({
    required this.asset,
  });

  @override
  State<_FloatingHeroImage> createState() =>
      _FloatingHeroImageState();
}

class _FloatingHeroImageState
    extends State<_FloatingHeroImage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final movement = math.sin(
            _animation.value * 2 * math.pi,
          );

          final scale = 1.025 + movement * 0.018;

          return Transform.translate(
            offset: Offset(0, movement * 9),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(movement * 0.018)
                ..rotateX(movement * 0.008),
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          );
        },
        child: AppImage(
          asset: widget.asset,
          icon: Icons.photo,
        ),
      ),
    );
  }
}

// BULLET ROW
class _BulletRow extends StatelessWidget {
  final _Bullet bullet;

  const _BulletRow({
    required this.bullet,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bullet.color.withOpacity(0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              bullet.icon,
              color: bullet.color,
              size: 20,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Text(
              context.tr(bullet.text),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// TEXT REVEAL ANIMATION
class _Reveal extends StatelessWidget {
  final int delay;
  final Widget child;

  const _Reveal({
    required this.delay,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 400 + delay * 110,
      ),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) {
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - v)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// 3D PAGE TRANSITIONS
class _PageFx extends StatelessWidget {
  final int index;
  final PageController controller;
  final PageStyle style;
  final Widget child;

  const _PageFx({
    required this.index,
    required this.controller,
    required this.style,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        var page = controller.initialPage.toDouble();

        if (controller.hasClients &&
            controller.position.haveDimensions) {
          page = controller.page ?? page;
        }

        final d = (index - page)
            .clamp(-1.0, 1.0)
            .toDouble();

        final a = d.abs();

        switch (style) {
          case PageStyle.cube:
            return Transform(
              alignment: d > 0
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(d * math.pi / 2),
              child: child,
            );

          case PageStyle.depth:
            return Opacity(
              opacity: (1 - a * 0.7)
                  .clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 1 - 0.18 * a,
                child: child,
              ),
            );

          case PageStyle.flip:
            return Opacity(
              opacity: a > 0.5 ? 0 : 1,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(d * math.pi),
                child: child,
              ),
            );

          case PageStyle.fade:
            return Opacity(
              opacity: (1 - a).clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 0.9 + 0.1 * (1 - a),
                child: child,
              ),
            );
        }
      },
    );
  }
}
