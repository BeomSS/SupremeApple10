import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

/// Placement selector for distinct AdMob banner ad units.
enum BannerPlacement {
  /// Top banner on HomeScreen.
  homeTop,

  /// Compact banner inside post-game GameOverDialog.
  scoreDialog,
}

/// Centralized Google AdMob IDs & session reset policy.
///
/// Automatically uses Google's official TEST ad unit IDs in Debug/Profile builds
/// (protecting your AdMob account from invalid self-click traffic during development)
/// and switches automatically to your REAL production iOS unit IDs in Release/Archive builds.
class AdConstants {
  const AdConstants._();

  /// Uses test ads automatically in Debug/Profile, real production ads in Release.
  static bool get useTestAds => !kReleaseMode;

  /// Background duration required to reset session back to HomeScreen and
  /// re-arm the 1-time post-first-game interstitial ad.
  static const Duration backgroundResetThreshold = Duration(hours: 1);

  /// Native iOS App Tracking Transparency MethodChannel.
  static const String attChannel = 'com.applegame.ten/att';

  // --- Official Google AdMob Test Unit IDs (Debug/Profile) ---
  static const String _iosTestBannerId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _iosTestInterstitialId =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _androidTestBannerId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _androidTestInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';

  // --- Production iOS AdMob Unit IDs (Release/Archive) ---
  static const String _iosProdHomeBannerId =
      'ca-app-pub-7270548473875604/7530280199';
  static const String _iosProdScoreBannerId =
      'ca-app-pub-7270548473875604/1894810136';
  static const String _iosProdInterstitialId =
      'ca-app-pub-7270548473875604/3455303813';

  // --- Production Android AdMob Unit IDs (configure when launching Android) ---
  static const String _androidProdBannerId = _androidTestBannerId;
  static const String _androidProdInterstitialId = _androidTestInterstitialId;

  static String bannerUnitId(BannerPlacement placement) {
    if (kIsWeb) return '';
    if (Platform.isIOS) {
      if (useTestAds) return _iosTestBannerId;
      return switch (placement) {
        BannerPlacement.homeTop => _iosProdHomeBannerId,
        BannerPlacement.scoreDialog => _iosProdScoreBannerId,
      };
    }
    return useTestAds ? _androidTestBannerId : _androidProdBannerId;
  }

  static String get interstitialUnitId {
    if (kIsWeb) return '';
    if (Platform.isIOS) {
      return useTestAds ? _iosTestInterstitialId : _iosProdInterstitialId;
    }
    return useTestAds ? _androidTestInterstitialId : _androidProdInterstitialId;
  }
}
