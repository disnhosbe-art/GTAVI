import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app_open_manager.dart';

/// Interstitial + Rewarded
class AdsManager {
  AdsManager._();
  static final AdsManager instance = AdsManager._();

  // TEST IDs
  static final String _interId = Platform.isAndroid
      ? 'ca-app-pub-5174809671951013/1116667667'
      : 'ca-app-pub-5174809671951013/1116667667';
  static final String _rewardedId = Platform.isAndroid
      ? 'ca-app-pub-5174809671951013/9683095387'
      : 'ca-app-pub-5174809671951013/9683095387';

  static const int _rewardedEvery = 4; // every 4th ad is a Rewarded offer
  static const int _freeAfterReward = 6; // taps without ads after a reward

  InterstitialAd? _inter;
  RewardedAd? _rewarded;
  bool _interLoading = false;
  bool _rewardedLoading = false;

  int _clicks = 0;
  int _adCount = 0;
  int _free = 0;
  bool _asking = false;

  bool? get rewardedReady => null;

  void init() {
    _loadInterstitial();
    _loadRewarded();
  }

  /// Use on buttons: one tap shows an ad, the next one doesn't.
  /// [go] always runs, even if the ad fails.
  Future<void> openWithAd(BuildContext context, VoidCallback go) async {
    if (_asking) return;

    if (_free > 0) {
      _free--;
      go();
      return;
    }

    _clicks++;
    if (_clicks.isEven) {
      go();
      return;
    }

    _adCount++;
    if (_adCount % _rewardedEvery != 0 || _rewarded == null) {
      showInterstitial(onDone: go);
      return;
    }

    _asking = true;
    final watch = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Remove ads'),
        content: const Text(
            'Watch a short video and get $_freeAfterReward taps without ads.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('No thanks'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Watch'),
          ),
        ],
      ),
    );
    _asking = false;

    if (watch == null) return;
    if (!watch) {
      go();
      return;
    }

    showRewarded(
      onReward: () => _free = _freeAfterReward,
      onDone: go,
    );
  }

  void _opened() => AppOpenManager.fullScreenShowing = true;

  void _closed() {
    AppOpenManager.fullScreenShowing = false;
    AppOpenManager.lastClosedAt = DateTime.now();
  }

  void _loadInterstitial() {
    if (_interLoading || _inter != null) return;
    _interLoading = true;
    InterstitialAd.load(
      adUnitId: _interId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interLoading = false;
          _inter = ad;
        },
        onAdFailedToLoad: (error) {
          _interLoading = false;
          debugPrint('Interstitial failed: $error');
        },
      ),
    );
  }

  /// [onDone] always runs.
  void showInterstitial({VoidCallback? onDone}) {
    final ad = _inter;
    if (ad == null || AppOpenManager.fullScreenShowing) {
      _loadInterstitial();
      onDone?.call();
      return;
    }
    _inter = null;
    _opened();

    void finish(InterstitialAd ad) {
      _closed();
      ad.dispose();
      _loadInterstitial();
      onDone?.call();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (ad, error) => finish(ad),
    );
    ad.show();
  }

  void _loadRewarded() {
    if (_rewardedLoading || _rewarded != null) return;
    _rewardedLoading = true;
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedLoading = false;
          _rewarded = ad;
        },
        onAdFailedToLoad: (error) {
          _rewardedLoading = false;
          debugPrint('Rewarded failed: $error');
        },
      ),
    );
  }

  void showRewarded({
    required VoidCallback onReward,
    VoidCallback? onDone,
  }) {
    final ad = _rewarded;
    if (ad == null || AppOpenManager.fullScreenShowing) {
      _loadRewarded();
      onDone?.call();
      return;
    }
    _rewarded = null;
    _opened();
    var earned = false;

    void finish(RewardedAd ad) {
      _closed();
      ad.dispose();
      _loadRewarded();
      if (earned) onReward();
      onDone?.call();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (ad, error) => finish(ad),
    );
    ad.show(onUserEarnedReward: (_, __) => earned = true);
  }
}