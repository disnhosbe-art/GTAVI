import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// false f splash, kaywli true mlli kayt7ell MainShell
final ValueNotifier<bool> showAds = ValueNotifier(false);

/// Height dyal l-banner (0 7ta kayt-loada)
final ValueNotifier<double> adHeight = ValueNotifier(0);

// TEST IDs. Bddelhom b dyalk mn AdMob 9bel ma t-publishi.
final String _bannerUnitId = Platform.isAndroid
    ? 'ca-app-pub-5174809671951013/3008333832'
    : 'ca-app-pub-5174809671951013/3008333832';

class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _started = false;
  int _retries = 0;
  Timer? _retryTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  void _log(String s) {
    debugPrint('AdBanner: $s');
  }

  void _scheduleRetry() {
    if (_retries >= 5 || !mounted) return;
    _retries++;
    _retryTimer?.cancel();
    _retryTimer = Timer(Duration(seconds: 10 * _retries), () {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    try {
      // -24 7it l-banner 3ndo 12 f kol jenb
      final width = MediaQuery.sizeOf(context).width.truncate() - 24;
      final adaptive =
      await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
          width);
      // ila rje3at null, kan-khdmo b banner 3adi
      final AdSize size = adaptive ?? AdSize.banner;
      if (!mounted) return;

      final ad = BannerAd(
        adUnitId: _bannerUnitId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (!mounted) return;
            setState(() => _loaded = true);
            adHeight.value = size.height.toDouble();
            _log('loaded');
          },
          onAdFailedToLoad: (ad, error) {
            _log('FAILED code=${error.code} ${error.message}');
            ad.dispose();
            if (_ad == ad) _ad = null;
            if (mounted) setState(() => _loaded = false);
            adHeight.value = 0;
            _scheduleRetry();
          },
        ),
      );
      _ad = ad;
      await ad.load();
    } catch (e) {
      _log('EXCEPTION $e');
      _scheduleRetry();
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    adHeight.value = 0;
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;

    // Ma-kayban walo (7ta l-black strip) 7ta l-ad y-t-loada
    if (!_loaded || ad == null) {
      return const SizedBox.shrink();
    }

    return Center(
      heightFactor: 1,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}

/// Banner b zwaya mdawra. Kaykhtafi ila l-ad ma-t-loadach.
class AdSlot extends StatelessWidget {
  const AdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: const AdBanner(),
    );
  }
}