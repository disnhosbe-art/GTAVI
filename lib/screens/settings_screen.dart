import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_settings.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import 'privacy_screen.dart';

const _languages = {
  'en': 'English',
  'fr': 'Français',
  'ar': 'العربية',
};

const _privacyUrl =
    'https://sites.google.com/view/gta-6-compan/%D8%A7%D9%84%D8%B5%D9%81%D8%AD%D8%A9-%D8%A7%D9%84%D8%B1%D8%A6%D9%8A%D8%B3%D9%8A%D8%A9';

// ───────────── NOTIFICATIONS (kolchi f had l-file) ─────────────

class AppNotifications {
  AppNotifications._();
  static final instance = AppNotifications._();

  final _plugin = FlutterLocalNotificationsPlugin();
  static const _key = 'notifications_enabled';
  bool _ready = false;

  // Kay-t-init b7dou mnin kan-7tajouh, ma khassek tbeddel walo f main()
  Future<void> _init() async {
    if (_ready) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    _ready = true;
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  /// Kayt-lb l-permission, o ila t9bblha kay-sjjel true.
  Future<bool> setEnabled(bool value) async {
    await _init();
    final prefs = await SharedPreferences.getInstance();

    if (!value) {
      await prefs.setBool(_key, false);
      await _plugin.cancelAll();
      return false;
    }

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final granted = (await android?.requestNotificationsPermission()) ??
        (await ios?.requestPermissions(
            alert: true, badge: true, sound: true)) ??
        false;

    await prefs.setBool(_key, granted);
    if (granted) await _showTest();
    return granted;
  }

  Future<void> _showTest() => _plugin.show(
    1,
    'GTA VI Companion',
    'Notifications are on!',
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'general',
        'General',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
  );
}

class _NotificationsTile extends StatefulWidget {
  const _NotificationsTile();

  @override
  State<_NotificationsTile> createState() => _NotificationsTileState();
}

class _NotificationsTileState extends State<_NotificationsTile> {
  bool _on = false;

  @override
  void initState() {
    super.initState();
    AppNotifications.instance.isEnabled().then((v) {
      if (mounted) setState(() => _on = v);
    });
  }

  Future<void> _change(bool value) async {
    try {
      final result = await AppNotifications.instance.setEnabled(value);
      if (mounted) setState(() => _on = result);
    } catch (e) {
      debugPrint('Notifications error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _NavRow(
      icon: _on
          ? Icons.notifications_active_rounded
          : Icons.notifications_off_rounded,
      color: AppColors.amber,
      title: context.tr('Notifications'),
      subtitle: context.tr('Get updates and news'),
      trailingWidget: _BellToggle(on: _on, onChanged: _change),
      onTap: () => _change(!_on),
    );
  }
}

// ───────────── SETTINGS SCREEN ─────────────

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;

    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final p = Pal.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              context.tr('Settings'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            centerTitle: false,
          ),
          body: Stack(
            children: [
              Positioned.fill(child: _StarField(isLight: s.isLight)),
              ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, kNavClearance),
                children: [
                  const _FadeIn(index: 0, child: _HeaderCard()),
                  const SizedBox(height: 24),

                  // Appearance
                  _FadeIn(
                    index: 1,
                    child: _SectionTitle(
                      title: 'Appearance',
                      icon: Icons.palette_rounded,
                    ),
                  ),
                  _FadeIn(
                    index: 1,
                    child: _Group(children: [
                      _NavRow(
                        icon: Icons.language_rounded,
                        color: AppColors.pink,
                        title: context.tr('Language'),
                        subtitle: context.tr('Choose your preferred language'),
                        value: _languages[s.locale.languageCode] ?? 'English',
                        onTap: () => _pickLanguage(context),
                      ),
                      _NavRow(
                        icon: s.isLight
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        color: AppColors.orange,
                        title: context.tr('Light mode'),
                        subtitle: context.tr('Change app appearance'),
                        trailingWidget: _ThemeToggle(
                          isLight: s.isLight,
                          onChanged: s.setLight,
                        ),
                        onTap: () => s.setLight(!s.isLight),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 24),

                  // App
                  _FadeIn(
                    index: 2,
                    child: _SectionTitle(
                      title: 'Application',
                      icon: Icons.apps_rounded,
                    ),
                  ),
                  _FadeIn(
                    index: 2,
                    child: _Group(children: [
                      const _NotificationsTile(),
                      _NavRow(
                        icon: Icons.star_rounded,
                        color: AppColors.amber,
                        title: context.tr('Rate the app'),
                        subtitle: context.tr('Share your experience'),
                        trailingWidget: Row(
                          mainAxisSize: MainAxisSize.min,
                          textDirection: TextDirection.ltr,
                          children: [
                            for (var i = 0; i < 5; i++)
                              Icon(
                                i < s.rating
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 16,
                                color: AppColors.amber,
                              ),
                          ],
                        ),
                        onTap: () => _rate(context),
                      ),
                      _NavRow(
                        icon: Icons.privacy_tip_rounded,
                        color: AppColors.purple,
                        title: context.tr('Privacy Policy'),
                        subtitle: context.tr('Read our privacy information'),
                        onTap: () => _openPrivacy(context),
                      ),
                      _NavRow(
                        icon: Icons.info_rounded,
                        color: AppColors.pink,
                        title: context.tr('About'),
                        subtitle: 'GTA VI Companion · 1.0.0',
                        onTap: () => _about(context),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 24),

                  // Disclaimer
                  _FadeIn(
                    index: 3,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _Badge(
                            icon: Icons.gavel_rounded,
                            color: AppColors.orange,
                            size: 34,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.tr(
                                'This is an unofficial fan app. It is not affiliated with or endorsed by Rockstar Games or Take-Two Interactive. All trademarks belong to their respective owners.',
                              ),
                              style: TextStyle(
                                color: p.textDim,
                                fontSize: 12,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: Text(
                      'GTA VI COMPANION',
                      style: TextStyle(
                        color: p.textDim.withOpacity(0.65),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openPrivacy(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(_privacyUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Privacy link error: $e');
    }

    // ila ma t7elch l-link, n-wrriw l-page li wst l-app
    if (!opened && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PrivacyScreen()),
      );
    }
  }

  void _pickLanguage(BuildContext context) {
    final p = Pal.of(context);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: p.card,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ctx.tr('Choose language'),
                style: TextStyle(
                  color: p.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final e in _languages.entries)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text(
                    e.value,
                    style: TextStyle(
                      color: p.text,
                      fontWeight:
                      AppSettings.instance.locale.languageCode == e.key
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: AppSettings.instance.locale.languageCode == e.key
                      ? const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.pink,
                  )
                      : null,
                  onTap: () {
                    AppSettings.instance.setLanguage(e.key);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _rate(BuildContext context) async {
    final s = AppSettings.instance;
    var value = s.rating;

    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final p = Pal.of(ctx);

          return AlertDialog(
            backgroundColor: p.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              ctx.tr('Rate the app'),
              textAlign: TextAlign.center,
              style: TextStyle(color: p.text, fontWeight: FontWeight.w800),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ctx.tr('How do you like the app?'),
                  style: TextStyle(color: p.textDim),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  textDirection: TextDirection.ltr,
                  children: [
                    for (var i = 0; i < 5; i++)
                      GestureDetector(
                        onTap: () => set(() => value = i + 1),
                        child: AnimatedScale(
                          scale: i < value ? 1.1 : 1,
                          duration: const Duration(milliseconds: 180),
                          child: Padding(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 3),
                            child: Icon(
                              i < value
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 38,
                              color: AppColors.amber,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.tr('Cancel')),
              ),
              TextButton(
                onPressed:
                value == 0 ? null : () => Navigator.pop(ctx, value),
                child: Text(
                  ctx.tr('Submit'),
                  style: const TextStyle(color: AppColors.pink),
                ),
              ),
            ],
          );
        },
      ),
    );

    if (result == null) return;

    await s.setRating(result);

    if (result >= 4) {
      try {
        final review = InAppReview.instance;
        if (await review.isAvailable()) {
          await review.requestReview();
        } else {
          await review.openStoreListing();
        }
      } catch (e) {
        debugPrint('Review error: $e');
      }
    }

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, kNavClearance),
        content: Text(context.tr('Thanks for your rating!')),
      ),
    );
  }

  void _about(BuildContext context) {
    final p = Pal.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Row(
          children: [
            const _Badge(
              icon: Icons.sports_esports_rounded,
              color: AppColors.pink,
              size: 38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'GTA VI Companion',
                style: TextStyle(
                  color: p.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Version 1.0.0\n\n'
              'Your companion for cheats, vehicles, characters '
              'and exploring Leonida.\n\n'
              'This is an unofficial fan-made application.',
          style: TextStyle(color: p.textDim, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              ctx.tr('Close'),
              style: const TextStyle(color: AppColors.pink),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────── REUSABLE PIECES ─────────────

/// Smooth fade + slide-up when the page opens.
class _FadeIn extends StatelessWidget {
  final int index;
  final Widget child;

  const _FadeIn({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 100),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Top card with the app name.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.pink, AppColors.orange],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pink.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.sports_esports_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GTA VI Companion',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Cheats · Vehicles · Characters · Map',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'v1.0.0',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Colored rounded square with an icon inside.
class _Badge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _Badge({super.key, required this.icon, required this.color, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? value;
  final Widget? trailingWidget;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.value,
    this.trailingWidget,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _Badge(icon: icon, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: p.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: p.textDim, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (value != null) ...[
              Text(
                value!,
                style: TextStyle(
                  color: p.textDim,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
            ],
            if (trailingWidget != null)
              trailingWidget!
            else
              Icon(Icons.chevron_right_rounded, color: p.textDim),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: _Badge(key: ValueKey(icon), icon: icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: p.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: p.textDim, fontSize: 12),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.white,
              activeTrackColor: AppColors.pink,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.pink),
          const SizedBox(width: 8),
          Text(
            context.tr(title).toUpperCase(),
            style: TextStyle(
              color: p.textDim,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;

  const _Group({required this.children});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 68,
                    color: p.border,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────── ANIMATED STARS BACKGROUND ─────────────

class _StarField extends StatefulWidget {
  final bool isLight;

  const _StarField({required this.isLight});

  @override
  State<_StarField> createState() => _StarFieldState();
}

class _Star {
  final double x, y, radius, phase, speed, drift;
  final bool pink;

  const _Star(this.x, this.y, this.radius, this.phase, this.speed, this.drift,
      this.pink);
}

class _StarFieldState extends State<_StarField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  late final List<_Star> _stars = () {
    final r = math.Random(7);
    return List.generate(
      70,
          (_) => _Star(
        r.nextDouble(),
        r.nextDouble(),
        0.6 + r.nextDouble() * 1.6,
        r.nextDouble(),
        (1 + r.nextInt(4)).toDouble(), // twinkle speed (cycles per loop)
        0.02 + r.nextDouble() * 0.06, // slow upward drift
        r.nextInt(5) == 0,
      ),
    );
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _StarPainter(_stars, _c, widget.isLight),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  final Animation<double> t;
  final bool isLight;

  _StarPainter(this.stars, this.t, this.isLight) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final base = isLight ? 0.55 : 1.0;

    for (final s in stars) {
      final twinkle =
          0.5 + 0.5 * math.sin(2 * math.pi * (t.value * s.speed * 10 + s.phase));
      final opacity = (0.12 + 0.6 * twinkle) * base;
      final y = ((s.y - t.value * s.drift * 10) % 1.0) * size.height;
      final pos = Offset(s.x * size.width, y);

      final color = s.pink
          ? AppColors.pink
          : (isLight ? AppColors.orange : Colors.white);

      // soft glow
      paint.color = color.withOpacity(opacity * 0.25);
      canvas.drawCircle(pos, s.radius * 3, paint);
      // core
      paint.color = color.withOpacity(opacity);
      canvas.drawCircle(pos, s.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.isLight != isLight;
}

// ───────────── SUN / MOON TOGGLE ─────────────

class _ThemeToggle extends StatelessWidget {
  final bool isLight;
  final ValueChanged<bool> onChanged;

  const _ThemeToggle({required this.isLight, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const w = 68.0;
    const h = 36.0;
    const knob = 28.0;

    return GestureDetector(
      onTap: () => onChanged(!isLight),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        width: w,
        height: h,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(h),
          gradient: LinearGradient(
            colors: isLight
                ? const [Color(0xFFFFD36E), Color(0xFFFF9F43)]
                : const [Color(0xFF1B2140), Color(0xFF3A2A5C)],
          ),
          boxShadow: [
            BoxShadow(
              color: (isLight ? AppColors.orange : AppColors.purple)
                  .withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // little decorations: stars at night, nothing by day
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: isLight ? 40 : 10,
              top: 5,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isLight ? 0 : 1,
                child: const Icon(Icons.star_rounded,
                    size: 9, color: Colors.white70),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: isLight ? 44 : 20,
              top: 16,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isLight ? 0 : 1,
                child: const Icon(Icons.star_rounded,
                    size: 6, color: Colors.white54),
              ),
            ),
            // the sliding knob
            AnimatedAlign(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              alignment:
              isLight ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: knob,
                height: knob,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (c, a) => RotationTransition(
                    turns: Tween(begin: 0.75, end: 1.0).animate(a),
                    child: ScaleTransition(scale: a, child: c),
                  ),
                  child: Icon(
                    isLight
                        ? Icons.wb_sunny_rounded
                        : Icons.nightlight_round,
                    key: ValueKey(isLight),
                    size: 18,
                    color: isLight
                        ? const Color(0xFFFF9F43)
                        : const Color(0xFF3A2A5C),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────── BELL TOGGLE (same style as the sun / moon one) ─────────────

class _BellToggle extends StatelessWidget {
  final bool on;
  final ValueChanged<bool> onChanged;

  const _BellToggle({required this.on, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const w = 68.0;
    const h = 36.0;
    const knob = 28.0;

    return GestureDetector(
      onTap: () => onChanged(!on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        width: w,
        height: h,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(h),
          gradient: LinearGradient(
            colors: on
                ? const [Color(0xFFFF3D81), Color(0xFFFF9F43)]
                : const [Color(0xFF2A2F45), Color(0xFF3B4160)],
          ),
          boxShadow: [
            BoxShadow(
              color: (on ? AppColors.pink : Colors.black).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // sound waves appear when ON
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: on ? 8 : 40,
              top: 8,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: on ? 1 : 0,
                child: const Icon(Icons.graphic_eq_rounded,
                    size: 14, color: Colors.white70),
              ),
            ),
            // little "off" dash when OFF
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: on ? 8 : 38,
              top: 15,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: on ? 0 : 1,
                child: Container(
                  width: 14,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.white38,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            // sliding knob with the bell
            AnimatedAlign(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              alignment: on ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: knob,
                height: knob,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (c, a) => RotationTransition(
                    // the bell "rings" when it turns on
                    turns: Tween(begin: on ? 0.9 : 1.1, end: 1.0).animate(
                      CurvedAnimation(parent: a, curve: Curves.elasticOut),
                    ),
                    child: ScaleTransition(scale: a, child: c),
                  ),
                  child: Icon(
                    on
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_rounded,
                    key: ValueKey(on),
                    size: 18,
                    color: on
                        ? const Color(0xFFFF3D81)
                        : const Color(0xFF3B4160),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
