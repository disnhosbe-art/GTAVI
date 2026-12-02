import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AppOpenManager {
  AppOpenManager._();
  static final AppOpenManager instance = AppOpenManager._();

  /// مشتركين مع الإعلانات الأخرى باش ما يطلعوش فوق بعضهم
  static bool fullScreenShowing = false;
  static DateTime? lastClosedAt;

  // TEST ID: بدلو بديالك قبل ما تنشر
  static final String _unitId = Platform.isAndroid
      ? 'ca-app-pub-5174809671951013/7132953668'
      : 'ca-app-pub-5174809671951013/7132953668';

  AppOpenAd? _ad;
  DateTime? _loadedAt;
  DateTime? _firstDeadline; // المهلة ديال المرة الأولى
  bool _loading = false;
  bool _started = false;
  bool _mainOpened = false;

  void init() {
    if (_started) return;
    _started = true;
    _load(); // كيتشارجا من الأول باش يكون واجد

    // ملي كتخرج وترجع للتطبيق
    AppStateEventNotifier.startListening();
    AppStateEventNotifier.appStateStream.listen((state) {
      debugPrint('AppOpen: state=$state');
      if (state == AppState.foreground && _mainOpened) show();
    });
  }

  /// كتعيط ليها ف MainShell: هنا كيطلع أول مرة
  void onMainOpened() {
    if (_mainOpened) return;
    _mainOpened = true;
    debugPrint('AppOpen: main opened, ready=${_ad != null}');

    if (_ad != null) {
      show();
    } else {
      // كنتسناوه 5 ثواني على الأكثر
      _firstDeadline = DateTime.now().add(const Duration(seconds: 5));
      _load();
    }
  }

  void _load() {
    if (_loading || _ad != null) return;
    _loading = true;

    AppOpenAd.load(
      adUnitId: _unitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('AppOpen: loaded');
          _loading = false;
          _ad = ad;
          _loadedAt = DateTime.now();

          final deadline = _firstDeadline;
          _firstDeadline = null;
          if (deadline != null && DateTime.now().isBefore(deadline)) {
            show();
          }
        },
        onAdFailedToLoad: (error) {
          debugPrint('AppOpen: FAILED ${error.code} ${error.message}');
          _loading = false;
          final deadline = _firstDeadline;
          if (deadline != null && DateTime.now().isBefore(deadline)) {
            Future.delayed(const Duration(seconds: 1), _load);
          }
        },
      ),
    );
  }

  void show() {
    if (fullScreenShowing) return;

    // باش ما يطلعش نيشان من بعد إعلان آخر
    final closed = lastClosedAt;
    if (closed != null &&
        DateTime.now().difference(closed) < const Duration(seconds: 2)) {
      return;
    }

    final ad = _ad;
    final expired = _loadedAt != null &&
        DateTime.now().difference(_loadedAt!) >= const Duration(hours: 4);

    if (ad == null || expired) {
      ad?.dispose();
      _ad = null;
      _load();
      return;
    }

    _ad = null;
    fullScreenShowing = true;

    void finish(AppOpenAd ad) {
      fullScreenShowing = false;
      lastClosedAt = DateTime.now();
      ad.dispose();
      _load(); // كنوجدو الجاي للمرة الجاية
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
      onAdShowedFullScreenContent: (ad) => debugPrint('AppOpen: showed'),
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('AppOpen: show FAILED ${error.message}');
        finish(ad);
      },
    );
    ad.show();
  }
}