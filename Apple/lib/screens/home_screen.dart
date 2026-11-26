import 'dart:math' as math;

import 'package:apple_game/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/ad_constants.dart';
import '../core/services/ad_service.dart';
import '../core/services/audio_service.dart';
import '../core/services/haptic_service.dart';
import '../core/services/leaderboard_service.dart';
import '../core/services/settings_service.dart';
import '../core/theme/app_theme.dart';
import '../game/models/game_mode.dart';
import '../game/widgets/apple_painter.dart';
import '../game/widgets/arcade_button.dart';
import '../game/widgets/dialogs/how_to_play_dialog.dart';
import '../game/widgets/dialogs/leaderboard_dialog.dart';
import '../game/widgets/dialogs/settings_dialog.dart';
import '../game/widgets/orchard_background.dart';
import '../game/widgets/top_banner_ad_bar.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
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
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bobController;

  @override
  void initState() {
    super.initState();
    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _bobController.dispose();
    super.dispose();
  }

  void _launchMode(GameMode mode) {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          mode: mode,
          settings: widget.settings,
          audio: widget.audio,
          haptics: widget.haptics,
          leaderboard: widget.leaderboard,
          adService: widget.adService,
          debugReserveBannerForTest: widget.debugReserveBannerForTest,
        ),
      ),
    );
  }

  Future<void> _handleRankedTap() async {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    final l10n = AppLocalizations.of(context)!;

    if (!widget.leaderboard.isIos) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            l10n.rankedMode,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Text(l10n.rankedAndroidNotice),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.ok),
            ),
          ],
        ),
      );
      return;
    }

    final status = await widget.leaderboard.refreshGameCenterStatus();
    if (!mounted) return;
    if (status.authenticated) {
      _launchMode(GameMode.ranked);
      return;
    }

    // Prompt Game Center sign-in for Ranked Mode
    final result = await showDialog<GameCenterStatus>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(
              Icons.sports_esports_rounded,
              color: AppColors.coralRed,
              size: 26,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.rankedRequiresGameCenterTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(l10n.rankedRequiresGameCenterBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.skyBlue,
            ),
            onPressed: () async {
              final next = await widget.leaderboard
                  .authenticateGameCenter(interactive: true);
              if (ctx.mounted) {
                Navigator.of(ctx).pop(next);
              }
            },
            icon: const Icon(Icons.login_rounded, size: 18),
            label: Text(l10n.gameCenterSignIn),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;
    if (result.authenticated) {
      _launchMode(GameMode.ranked);
    } else if (result.error != null && result.error!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.entitlementMissing
                ? l10n.gameCenterUnavailable
                : '${l10n.gameCenterUnavailable}\n(${result.error})',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _openLeaderboard() {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    showDialog<void>(
      context: context,
      builder: (_) => LeaderboardDialog(
        leaderboard: widget.leaderboard,
        audio: widget.audio,
        haptics: widget.haptics,
      ),
    );
  }

  void _openHowToPlay() {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    showDialog<void>(
      context: context,
      builder: (_) => const HowToPlayDialog(),
    );
  }

  void _openSettings() {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    showDialog<void>(
      context: context,
      builder: (_) => SettingsDialog(
        settings: widget.settings,
        audio: widget.audio,
        haptics: widget.haptics,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: OrchardBackground(
        child: SafeArea(
          child: Column(
            children: [
              TopBannerAdBar(
                adService: widget.adService,
                placement: BannerPlacement.homeTop,
                debugReserveHeightForTest: widget.debugReserveBannerForTest,
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompactHeight = constraints.maxHeight < 400;
                    final isTablet = constraints.maxWidth >= 900 &&
                        constraints.maxHeight >= 560;
                    final maxContentW = isTablet ? 880.0 : 740.0;

                    return Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxContentW),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 36 : 18,
                            vertical: isCompactHeight ? 4 : 14,
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 36 : 20,
                              vertical: isCompactHeight ? 8 : 22,
                            ),
                      decoration: BoxDecoration(
                        color: AppColors.cardCream.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppColors.boardBorder,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.boardOuterRim.withValues(
                              alpha: 0.32,
                            ),
                            offset: const Offset(0, 6),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Left Hero Brand Column
                          Expanded(
                            flex: 5,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedBuilder(
                                  animation: _bobController,
                                  builder: (context, _) {
                                    final phase =
                                        _bobController.value * math.pi * 2;
                                    final dy1 = math.sin(phase) * 5.0;
                                    final dy2 = math.sin(phase + 1.2) * 5.0;
                                    final appleSize = isTablet
                                        ? 68.0
                                        : (isCompactHeight ? 50.0 : 60.0);
                                    return FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Transform.translate(
                                            offset: Offset(0, dy1),
                                            child: CuteAppleIcon(
                                              size: appleSize,
                                              value: 3,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                            child: Text(
                                              '+',
                                              style: TextStyle(
                                                fontSize: isTablet ? 28 : 24,
                                                fontWeight: FontWeight.w900,
                                                color: AppColors
                                                    .primaryGreenShadow,
                                              ),
                                            ),
                                          ),
                                          Transform.translate(
                                            offset: Offset(0, dy2),
                                            child: CuteAppleIcon(
                                              size: appleSize,
                                              value: 7,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                            child: Text(
                                              '=',
                                              style: TextStyle(
                                                fontSize: isTablet ? 28 : 24,
                                                fontWeight: FontWeight.w900,
                                                color: AppColors
                                                    .primaryGreenShadow,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: isTablet ? 14 : 10,
                                              vertical: isTablet ? 8 : 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.sunnyYellow,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color:
                                                    AppColors.sunnyYellowShadow,
                                                width: 2.5,
                                              ),
                                            ),
                                            child: Text(
                                              '10!',
                                              style: TextStyle(
                                                fontSize: isTablet ? 26 : 22,
                                                fontWeight: FontWeight.w900,
                                                color: AppColors.textDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: isCompactHeight ? 8 : 14),

                                Text(
                                  l10n.appTitle,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: isTablet
                                        ? 44
                                        : (isCompactHeight ? 30 : 36),
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.coralRed,
                                    letterSpacing: -0.5,
                                    height: 1.05,
                                    shadows: const [
                                      Shadow(
                                        color: Color(0x33CE343B),
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: isCompactHeight ? 4 : 8),
                                Text(
                                  l10n.appSubtitle,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: isTablet ? 16 : 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                SizedBox(height: isCompactHeight ? 10 : 16),

                                // Best Score Badge
                                AnimatedBuilder(
                                  animation: widget.leaderboard,
                                  builder: (context, _) {
                                    final best =
                                        widget.leaderboard.classicBestScore;
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: AppColors.sunnyYellow,
                                          width: 2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.emoji_events_rounded,
                                            color: AppColors.sunnyYellowShadow,
                                            size: 19,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${l10n.bestScore}: ${l10n.scoreUnit(best)}',
                                            style: TextStyle(
                                              fontSize: isTablet ? 15 : 13,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),

                          SizedBox(width: isTablet ? 30 : 18),

                          // Right Action Menu Column
                          Expanded(
                            flex: 6,
                            child: AnimatedBuilder(
                              animation: widget.leaderboard,
                              builder: (context, _) {
                                final isGcReady = widget
                                    .leaderboard.gameCenterStatus.authenticated;

                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // 1. Classic Mode CTA
                                    _ModeButton(
                                      onPressed: () =>
                                          _launchMode(GameMode.classic),
                                      color: AppColors.primaryGreen,
                                      shadowColor: AppColors.primaryGreenShadow,
                                      icon: Icons.play_arrow_rounded,
                                      title: l10n.classicMode,
                                      subtitle: l10n.classicModeDesc,
                                      badge: l10n.classicTimeBadge,
                                      compact: isCompactHeight,
                                      tablet: isTablet,
                                    ),
                                    SizedBox(height: isCompactHeight ? 7 : 11),

                                    // 2. Ranked Mode CTA (Game Center exclusive)
                                    _ModeButton(
                                      onPressed: _handleRankedTap,
                                      color: AppColors.coralRed,
                                      shadowColor: AppColors.coralRedShadow,
                                      icon: isGcReady
                                          ? Icons.emoji_events_rounded
                                          : Icons.lock_outline_rounded,
                                      title: l10n.rankedMode,
                                      subtitle: l10n.rankedModeDesc,
                                      badge: l10n.rankedTimeBadge,
                                      compact: isCompactHeight,
                                      tablet: isTablet,
                                    ),
                                    SizedBox(height: isCompactHeight ? 7 : 11),

                                    // 3. Practice Mode CTA
                                    _ModeButton(
                                      onPressed: () =>
                                          _launchMode(GameMode.practice),
                                      color: AppColors.skyBlue,
                                      shadowColor: AppColors.skyBlueShadow,
                                      icon: Icons.school_rounded,
                                      title: l10n.practiceMode,
                                      subtitle: l10n.practiceModeDesc,
                                      compact: isCompactHeight,
                                      tablet: isTablet,
                                    ),
                                    SizedBox(height: isCompactHeight ? 8 : 12),

                                    // Secondary Utility Row: Ranking / How To / Settings
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ArcadeButton(
                                            onPressed: _openLeaderboard,
                                            color: AppColors.sunnyYellow,
                                            shadowColor:
                                                AppColors.sunnyYellowShadow,
                                            borderRadius: 15,
                                            depth: 4,
                                            padding: EdgeInsets.symmetric(
                                              vertical:
                                                  isCompactHeight ? 8 : 11,
                                              horizontal: 6,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons.emoji_events_rounded,
                                                  color: AppColors.textDark,
                                                  size: 17,
                                                ),
                                                const SizedBox(width: 5),
                                                Flexible(
                                                  child: Text(
                                                    l10n.ranking,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: AppColors.textDark,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      fontSize: 12.5,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ArcadeButton(
                                            onPressed: _openHowToPlay,
                                            color: AppColors.berryPurple,
                                            shadowColor:
                                                AppColors.berryPurpleShadow,
                                            borderRadius: 15,
                                            depth: 4,
                                            padding: EdgeInsets.symmetric(
                                              vertical:
                                                  isCompactHeight ? 8 : 11,
                                              horizontal: 6,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons.help_outline_rounded,
                                                  color: Colors.white,
                                                  size: 17,
                                                ),
                                                const SizedBox(width: 4),
                                                Flexible(
                                                  child: Text(
                                                    l10n.howToPlay,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      fontSize: 12.5,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ArcadeButton(
                                          onPressed: _openSettings,
                                          color: const Color(0xFF7B8FA1),
                                          shadowColor: const Color(0xFF566877),
                                          borderRadius: 15,
                                          depth: 4,
                                          padding: EdgeInsets.symmetric(
                                            vertical: isCompactHeight ? 8 : 11,
                                            horizontal: 13,
                                          ),
                                          child: const Icon(
                                            Icons.settings_rounded,
                                            color: Colors.white,
                                            size: 19,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.onPressed,
    required this.color,
    required this.shadowColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.compact,
    required this.tablet,
  });

  final VoidCallback onPressed;
  final Color color;
  final Color shadowColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final bool compact;
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    return ArcadeButton(
      onPressed: onPressed,
      color: color,
      shadowColor: shadowColor,
      borderRadius: 18,
      depth: compact ? 4.5 : 5.5,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 8 : 12,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(compact ? 6 : 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: compact ? 22 : 25),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: tablet ? 19 : (compact ? 15.5 : 17),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 1.5),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w700,
                    fontSize: tablet ? 12.5 : 10.5,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
