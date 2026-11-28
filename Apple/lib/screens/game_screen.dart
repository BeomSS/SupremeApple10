import 'package:apple_game/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/ad_service.dart';
import '../core/services/audio_service.dart';
import '../core/services/haptic_service.dart';
import '../core/services/leaderboard_service.dart';
import '../core/services/settings_service.dart';
import '../core/theme/app_theme.dart';
import '../game/logic/game_controller.dart';
import '../game/models/game_mode.dart';
import '../game/widgets/apple_board.dart';
import '../game/widgets/apple_painter.dart';
import '../game/widgets/arcade_button.dart';
import '../game/widgets/dialogs/game_over_dialog.dart';
import '../game/widgets/dialogs/leaderboard_dialog.dart';
import '../game/widgets/dialogs/settings_dialog.dart';
import '../game/widgets/hud_panel.dart';
import '../game/widgets/orchard_background.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    this.orientation = BoardOrientation.landscape,
    required this.settings,
    required this.audio,
    required this.haptics,
    required this.leaderboard,
    required this.adService,
    this.debugReserveBannerForTest = false,
  });

  final GameMode mode;
  final BoardOrientation orientation;
  final SettingsService settings;
  final AudioService audio;
  final HapticService haptics;
  final LeaderboardService leaderboard;
  final AdService adService;
  final bool debugReserveBannerForTest;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final GameController _controller;
  bool _shownGameOverDialog = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.orientation.applyDeviceOrientation();
    widget.adService.ensureInterstitialForOrientation(widget.orientation);
    _controller = GameController(
      mode: widget.mode,
      orientation: widget.orientation,
      audio: widget.audio,
      haptics: widget.haptics,
      leaderboard: widget.leaderboard,
    );
    _controller.addListener(_onControllerUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.audio.playStart();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-pause immediately on Notification Center, Control Center, incoming call,
    // app switcher, or backgrounding so the timer freezes and the board is hidden.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (!_controller.isGameOver && !_controller.isPaused) {
        _controller.pause();
      }
    }
  }

  void _onControllerUpdate() {
    if (_controller.isGameOver && !_shownGameOverDialog) {
      _shownGameOverDialog = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        // Show once-per-session interstitial ad right before the score dialog
        // on the first completed game only (2nd+ games open score immediately).
        await widget.adService.showFirstGameInterstitialIfEligible(
          orientation: widget.orientation,
        );
        if (!mounted) return;
        await _showGameOverDialog();
      });
    }
  }

  Future<void> _showGameOverDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, _) {
            final best = widget.mode == GameMode.classic
                ? widget.leaderboard.classicBestScore
                : widget.leaderboard.practiceBestScore;
            return GameOverDialog(
              mode: widget.mode,
              endReason: _controller.endReason ?? GameEndReason.timeUp,
              score: _controller.score,
              bestScore: best,
              remainingSeconds: _controller.remainingSeconds,
              bestRankedSeconds: widget.leaderboard.rankedBestSeconds,
              maxCombo: _controller.maxCombo,
              multiClears: _controller.multiClears,
              isNewBest: _controller.isNewBest,
              adService: widget.adService,
              debugReserveBannerForTest: widget.debugReserveBannerForTest,
              onPlayAgain: () {
                Navigator.of(dialogContext).pop();
                _shownGameOverDialog = false;
                _controller.startGame();
              },
              onBackToHome: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              onOpenRanking: widget.mode != GameMode.practice
                  ? () {
                      showDialog<void>(
                        context: context,
                        builder: (_) => LeaderboardDialog(
                          leaderboard: widget.leaderboard,
                          audio: widget.audio,
                          haptics: widget.haptics,
                          initialMode: widget.mode,
                        ),
                      );
                    }
                  : null,
            );
          },
        );
      },
    );
  }

  Future<void> _confirmAndReset() async {
    widget.audio.playButton();
    widget.haptics.onButtonTap();

    if (_controller.score == 0 || _controller.isGameOver) {
      _shownGameOverDialog = false;
      _controller.startGame();
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n.confirmResetTitle,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(l10n.confirmResetMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _shownGameOverDialog = false;
      _controller.startGame();
    }
  }

  Future<void> _confirmAndExit() async {
    widget.audio.playButton();
    widget.haptics.onButtonTap();

    if (_controller.score == 0 || _controller.isGameOver) {
      Navigator.of(context).pop();
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n.confirmHomeTitle,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(l10n.confirmHomeMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.coralRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
    }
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

  void _handleHintTap() {
    final found = _controller.requestHint();
    if (!found && mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.noHintAvailable),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _handleResumeTap() {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    _controller.resume();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          OrchardBackground(
            child: SafeArea(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  widget.settings,
                  widget.leaderboard,
                ]),
                builder: (context, _) {
                  final best = widget.mode == GameMode.classic
                      ? widget.leaderboard.classicBestScore
                      : widget.leaderboard.practiceBestScore;

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final aspectRatio = constraints.maxWidth /
                          (constraints.maxHeight == 0
                              ? 1
                              : constraints.maxHeight);
                      // Wide landscape phones -> Right-side HUD rail (100% height for 17x10 board)
                      // Portrait phones & tablets -> Top HUD bar (maximizes 10x17 or tablet board)
                      final useSideRail =
                          widget.orientation == BoardOrientation.landscape &&
                              aspectRatio >= 1.62;

                      final board = AppleBoard(
                        controller: _controller,
                        showDragSum: widget.settings.showDragSum,
                      );

                      final hud = GameHudPanel(
                        controller: _controller,
                        bestScore: best,
                        rankedBestSeconds: widget.leaderboard.rankedBestSeconds,
                        isSideRail: useSideRail,
                        onHomeTap: _confirmAndExit,
                        onResetTap: _confirmAndReset,
                        onSettingsTap: _openSettings,
                        onHintTap: _handleHintTap,
                      );

                      if (useSideRail) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Expanded(child: board),
                              const SizedBox(width: 10),
                              hud,
                            ],
                          ),
                        );
                      }

                      final isPortraitPhone =
                          widget.orientation == BoardOrientation.portrait &&
                              constraints.maxWidth < 700;
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isPortraitPhone ? 8 : 14,
                          vertical: isPortraitPhone ? 8 : 14,
                        ),
                        child: Column(
                          children: [
                            hud,
                            SizedBox(height: isPortraitPhone ? 8 : 12),
                            Expanded(child: board),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Full-screen 100% opaque anti-cheat pause curtain
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              if (!_controller.isPaused || _controller.isGameOver) {
                return const SizedBox.shrink();
              }
              return _PauseOverlay(
                controller: _controller,
                onResume: _handleResumeTap,
                onRestart: _confirmAndReset,
                onHome: _confirmAndExit,
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Full-screen opaque pause curtain that completely hides the apple board
/// (preventing screenshot/app-switcher peeking) until the player resumes.
class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.controller,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  final GameController controller;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  String _summaryText(AppLocalizations l10n) {
    if (controller.mode == GameMode.ranked) {
      return '${l10n.remainingApples} ${controller.remainingApples} · ${controller.remainingSeconds.toStringAsFixed(1)}s';
    }
    if (controller.mode == GameMode.classic) {
      final total = controller.remainingSeconds.ceil().clamp(0, 999);
      final m = total ~/ 60;
      final s = (total % 60).toString().padLeft(2, '0');
      return '${l10n.score} ${controller.score} · $m:$s';
    }
    return '${l10n.score} ${controller.score}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return OrchardBackground(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 22,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardCream,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.boardBorder, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.boardOuterRim.withValues(alpha: 0.30),
                      offset: const Offset(0, 5),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CuteAppleIcon(size: 38, drawNumber: false),
                        const SizedBox(width: 10),
                        Text(
                          l10n.pausedTitle,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.cardBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _summaryText(l10n),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryGreenShadow,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.pausedMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ArcadeButton(
                        onPressed: onResume,
                        color: AppColors.primaryGreen,
                        shadowColor: AppColors.primaryGreenShadow,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.resume,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ArcadeButton(
                            onPressed: onRestart,
                            color: AppColors.skyBlue,
                            shadowColor: AppColors.skyBlueShadow,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            depth: 4,
                            child: Center(
                              child: Text(
                                l10n.reset,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ArcadeButton(
                            onPressed: onHome,
                            color: AppColors.sunnyYellow,
                            shadowColor: AppColors.sunnyYellowShadow,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            depth: 4,
                            child: Center(
                              child: Text(
                                l10n.backToHome,
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
