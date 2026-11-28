import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/ad_constants.dart';
import '../../game/models/game_mode.dart';

/// Manages Google AdMob initialization, ATT authorization, the once-per-session
/// post-first-game interstitial ad, and the 1-hour background reset rule.
class AdService extends ChangeNotifier {
  AdService({this.adsEnabled = true});

  static const String _keyLastBackgroundMs = 'ad_last_background_ms_v1';
  static const MethodChannel _attChannel = MethodChannel(AdConstants.attChannel);

  /// Can be disabled in headless unit/widget tests.
  final bool adsEnabled;

  bool _sdkInitialized = false;
  bool _hasShownSessionInterstitial = false;
  bool _isLoadingInterstitial = false;
  InterstitialAd? _interstitialAd;
  BoardOrientation? _loadedOrientation;
  BoardOrientation? _loadingOrientation;
  DateTime? _lastBackgroundAt;

  bool get isSupportedPlatform =>
      adsEnabled && !kIsWeb && (Platform.isIOS || Platform.isAndroid);
  bool get isSdkInitialized => _sdkInitialized;
  bool get hasShownSessionInterstitial => _hasShownSessionInterstitial;
  BoardOrientation? get loadedOrientation => _loadedOrientation;

  /// Requests iOS ATT authorization (after first frame) and initializes AdMob SDK.
  /// Interstitial preloading is triggered once the player selects an orientation
  /// so the ad matches the active screen orientation (avoiding iOS close-button clipping).
  Future<void> init() async {
    if (!isSupportedPlatform || _sdkInitialized) return;

    // On iOS, request App Tracking Transparency before initializing ad SDK.
    if (Platform.isIOS) {
      try {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await _attChannel
            .invokeMethod<int>('requestTrackingAuthorization')
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint('AdService: ATT prompt skipped: $e');
      }
    }

    try {
      await MobileAds.instance.initialize();
      _sdkInitialized = true;
      notifyListeners();
      if (_loadingOrientation != null && _interstitialAd == null) {
        final target = _loadingOrientation!;
        _loadingOrientation = null;
        ensureInterstitialForOrientation(target);
      }
    } catch (e) {
      debugPrint('AdService: MobileAds init error: $e');
    }
  }

  /// Preloads a single interstitial ad matched to [orientation].
  /// If an ad was previously loaded for the opposite orientation, it is disposed
  /// and reloaded so iOS safe-area / close-button hitboxes stay properly aligned.
  void ensureInterstitialForOrientation(BoardOrientation orientation) {
    if (!isSupportedPlatform) return;
    if (_hasShownSessionInterstitial) return;

    if (!_sdkInitialized) {
      // Remember desired orientation so init() loads it once SDK is ready.
      _loadingOrientation = orientation;
      return;
    }

    if (_interstitialAd != null) {
      if (_loadedOrientation == orientation) {
        return;
      }
      // Dispose ad loaded in opposite orientation before loading a fresh one.
      _interstitialAd!.dispose();
      _interstitialAd = null;
      _loadedOrientation = null;
    }

    if (_isLoadingInterstitial) {
      if (_loadingOrientation == orientation) {
        return;
      }
      // Update desired orientation; stale callback will discard itself on finish.
      _loadingOrientation = orientation;
      return;
    }

    _preloadInterstitialFor(orientation);
  }

  void _preloadInterstitialFor(BoardOrientation orientation) {
    final unitId = AdConstants.interstitialUnitId;
    if (unitId.isEmpty) return;

    _isLoadingInterstitial = true;
    _loadingOrientation = orientation;

    InterstitialAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingInterstitial = false;
          if (_hasShownSessionInterstitial) {
            ad.dispose();
            return;
          }
          // If player switched orientation while this ad was loading, discard
          // and reload for the latest requested orientation.
          final desired = _loadingOrientation;
          if (desired != null && desired != orientation) {
            ad.dispose();
            _preloadInterstitialFor(desired);
            return;
          }
          _interstitialAd = ad;
          _loadedOrientation = orientation;
        },
        onAdFailedToLoad: (error) {
          _isLoadingInterstitial = false;
          debugPrint('AdService: interstitial load failed: ${error.message}');
        },
      ),
    );
  }

  /// Shows the interstitial ad ONCE per session right after the first game ends
  /// and before the score dialog appears. Never shows on 2nd+ games in the same
  /// session, never shows an orientation-mismatched ad, and never blocks if offline.
  Future<void> showFirstGameInterstitialIfEligible({
    BoardOrientation? orientation,
  }) async {
    if (!isSupportedPlatform) return;
    if (_hasShownSessionInterstitial) return;

    final ad = _interstitialAd;
    if (ad == null) {
      // Ad wasn't ready (e.g. offline); don't block the player's score dialog.
      if (orientation != null) {
        ensureInterstitialForOrientation(orientation);
      }
      return;
    }

    // Never show an ad loaded in the opposite orientation (prevents iOS X-button clipping).
    if (orientation != null &&
        _loadedOrientation != null &&
        _loadedOrientation != orientation) {
      ad.dispose();
      _interstitialAd = null;
      _loadedOrientation = null;
      ensureInterstitialForOrientation(orientation);
      return;
    }

    _interstitialAd = null;
    _loadedOrientation = null;
    _hasShownSessionInterstitial = true;

    final completer = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('AdService: interstitial show failed: ${error.message}');
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
    );

    try {
      await ad.show();
      // Wait for user to dismiss the ad (with generous safety cap)
      await completer.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () {},
      );
    } catch (e) {
      debugPrint('AdService: interstitial show error: $e');
      ad.dispose();
    }
  }

  /// Records the timestamp when the app transitions to the background.
  Future<void> recordBackgrounded({DateTime? now}) async {
    final ts = now ?? DateTime.now();
    _lastBackgroundAt = ts;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastBackgroundMs, ts.millisecondsSinceEpoch);
  }

  /// Checks whether the app was in the background for >= 1 hour.
  /// If so, resets the once-per-session interstitial counter, preloads a fresh
  /// interstitial, and returns `true` so the app resets back to HomeScreen.
  Future<bool> checkBackgroundResetOnResume({DateTime? now}) async {
    final current = now ?? DateTime.now();
    DateTime? pausedAt = _lastBackgroundAt;
    final prefs = await SharedPreferences.getInstance();

    if (pausedAt == null) {
      final savedMs = prefs.getInt(_keyLastBackgroundMs);
      if (savedMs != null) {
        pausedAt = DateTime.fromMillisecondsSinceEpoch(savedMs);
      }
    }

    _lastBackgroundAt = null;
    await prefs.remove(_keyLastBackgroundMs);

    if (pausedAt == null) return false;

    final elapsed = current.difference(pausedAt);
    if (elapsed >= AdConstants.backgroundResetThreshold) {
      resetSessionInterstitial();
      return true;
    }
    return false;
  }

  /// Re-arms the once-per-session post-first-game interstitial ad.
  void resetSessionInterstitial() {
    _hasShownSessionInterstitial = false;
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _loadedOrientation = null;
    _loadingOrientation = null;
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _loadedOrientation = null;
    super.dispose();
  }
}
