import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:gta6compa/ads/ad_banner.dart';
import 'package:gta6compa/ads/ads_manager.dart';
import 'package:gta6compa/ads/app_open_manager.dart';
import 'package:gta6compa/core/notifications.dart';
import 'core/app_settings.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تحميل الإعدادات مع مهلة حتى لا يعلق التطبيق
  try {
    await AppSettings.instance.load().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('Settings load failed: $e');
  }

  // الواجهة تظهر أولاً
  runApp(const GtaCompanionApp());

  // كل الخدمات الثقيلة بعد ظهور الواجهة
  _initServices();
}

Future<void> _initServices() async {
  try {
    await MobileAds.instance.initialize();
    AdsManager.instance.init();
    AppOpenManager.instance.init();
  } catch (e) {
    debugPrint('Ads init failed: $e');
  }

  try {
    await AppNotifications.instance.init().timeout(const Duration(seconds: 5));
  } catch (e) {
    debugPrint('Notifications init failed: $e');
  }
}

class GtaCompanionApp extends StatelessWidget {
  const GtaCompanionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        final s = AppSettings.instance;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'GTA VI Companion',
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: s.themeMode,
          locale: s.locale,
          supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            final safeBottom = MediaQuery.paddingOf(context).bottom;
            return ValueListenableBuilder<bool>(
              valueListenable: showAds,
              child: child,
              builder: (context, visible, child) => Stack(
                children: [
                  child ?? const SizedBox.shrink(),
                  if (visible)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: safeBottom + kNavClearance - 11,
                      child: MediaQuery.removePadding(
                        context: context,
                        removeBottom: true,
                        child: const AdSlot(),
                      ),
                    ),
                ],
              ),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}