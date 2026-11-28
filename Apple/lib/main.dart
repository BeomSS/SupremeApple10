import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:apple_game/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/services/ad_service.dart';
import 'core/services/audio_service.dart';
import 'core/services/haptic_service.dart';
import 'core/services/leaderboard_service.dart';
import 'core/services/settings_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'game/models/game_mode.dart';
import 'screens/home_screen.dart';

Future<void> _initFirebaseAndCrashlytics() async {
  final options = DefaultFirebaseOptions.currentPlatformOrNull;
  if (options == null) return;
  try {
    await Firebase.initializeApp(options: options);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

    // Forward uncaught Flutter framework errors to Firebase Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Forward uncaught asynchronous/platform errors to Firebase Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (e) {
    debugPrint('Firebase/Crashlytics init skipped: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase & Crashlytics early (never blocks if unconfigured/offline)
  await _initFirebaseAndCrashlytics();

  // Allow both Portrait and Landscape on the main menu; gameplay locks to
  // the player's chosen orientation (17x10 Landscape or 10x17 Portrait).
  await BoardOrientationX.allowAllOrientations();
  // On Android, enable sticky immersive mode for edge-swipe protection.
  // On iOS, native GameFlutterViewController owns edge gesture deferral
  // (`preferredScreenEdgesDeferringSystemGestures = .all`) so we avoid
  // calling setEnabledSystemUIMode(immersiveSticky) which overrides 2-swipe deferral.
  if (!kIsWeb && Platform.isAndroid) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  final settings = SettingsService();
  await settings.load();

  final audio = AudioService(settings);
  final haptics = HapticService(settings);
  final leaderboard = LeaderboardService();
  await leaderboard.init();

  final adService = AdService();

  runApp(
    AppleGameApp(
      settings: settings,
      audio: audio,
      haptics: haptics,
      leaderboard: leaderboard,
      adService: adService,
    ),
  );

  // Initialize audio pool, Game Center auth, and AdMob SDK in the background
  // so app launch enters HomeScreen immediately without blocking.
  unawaited(audio.init());
  unawaited(adService.init());
  if (leaderboard.isIos) {
    unawaited(leaderboard.authenticateGameCenter(interactive: false));
  }
}

class AppleGameApp extends StatefulWidget {
  const AppleGameApp({
    super.key,
    required this.settings,
    required this.audio,
    required this.haptics,
    required this.leaderboard,
    required this.adService,
    this.debugReserveBannerForTest = false,
  });

  final SettingsService settings;
  final AudioService audio;
  final HapticService haptics;
  final LeaderboardService leaderboard;
  final AdService adService;
  final bool debugReserveBannerForTest;

  @override
  State<AppleGameApp> createState() => _AppleGameAppState();
}

class _AppleGameAppState extends State<AppleGameApp>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      unawaited(widget.adService.recordBackgrounded());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_handleResume());
    }
  }

  Future<void> _handleResume() async {
    final shouldResetSession =
        await widget.adService.checkBackgroundResetOnResume();
    if (shouldResetSession && mounted) {
      // Return to HomeScreen so the user starts a fresh session (and the
      // once-per-session post-first-game interstitial counter is re-armed).
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.settings,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) =>
              AppLocalizations.of(context)?.appTitle ?? '사과게임',
          theme: AppTheme.buildTheme(),
          locale: widget.settings.locale,
          supportedLocales: const [
            Locale('ko'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: HomeScreen(
            settings: widget.settings,
            audio: widget.audio,
            haptics: widget.haptics,
            leaderboard: widget.leaderboard,
            adService: widget.adService,
            debugReserveBannerForTest: widget.debugReserveBannerForTest,
          ),
        );
      },
    );
  }
}
