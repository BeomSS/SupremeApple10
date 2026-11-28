import 'package:apple_game/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/ad_constants.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../logic/game_controller.dart';
import '../../models/game_mode.dart';
import '../apple_painter.dart';
import '../arcade_button.dart';
import '../top_banner_ad_bar.dart';

class GameOverDialog extends StatelessWidget {
  const GameOverDialog({
    super.key,
    required this.mode,
    required this.endReason,
    required this.score,
    required this.bestScore,
    this.remainingSeconds = 0.0,
    this.bestRankedSeconds = 0.0,
    required this.maxCombo,
    required this.multiClears,
    required this.isNewBest,
    required this.onPlayAgain,
    required this.onBackToHome,
    this.onOpenRanking,
    this.adService,
    this.debugReserveBannerForTest = false,
  });

  final GameMode mode;
  final GameEndReason endReason;
  final int score;
  final int bestScore;
  final double remainingSeconds;
  final double bestRankedSeconds;
  final int maxCombo;
  final int multiClears;
  final bool isNewBest;
  final VoidCallback onPlayAgain;
  final VoidCallback onBackToHome;
  final VoidCallback? onOpenRanking;
  final AdService? adService;
  final bool debugReserveBannerForTest;

  bool get _isRankedClear =>
      mode == GameMode.ranked && endReason == GameEndReason.perfectClear;

  bool get _isRankedFail =>
      mode == GameMode.ranked && endReason != GameEndReason.perfectClear;

  String _title(AppLocalizations l10n) {
    if (_isRankedClear) return l10n.rankedClearTitle;
    if (_isRankedFail) return l10n.rankedFailedTitle;
    return switch (endReason) {
      GameEndReason.perfectClear => l10n.perfectClearTitle,
      GameEndReason.noMoreMoves => l10n.noMoreMovesTitle,
      GameEndReason.practiceFinished => l10n.practiceCompleteTitle,
      GameEndReason.timeUp => l10n.gameOverTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final screenW = MediaQuery.sizeOf(context).width;
    final isNarrow = screenW < 420;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 14 : 24,
        vertical: 16,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isNarrow ? 14 : 20,
            14,
            isNarrow ? 14 : 20,
            18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Scoreboard banner ad (separated from bottom action buttons)
              if (adService != null) ...[
                TopBannerAdBar(
                  adService: adService!,
                  placement: BannerPlacement.scoreDialog,
                  forceCompactSize: true,
                  debugReserveHeightForTest: debugReserveBannerForTest,
                ),
                const SizedBox(height: 6),
              ],
              // Title & New Best Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isRankedClear)
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.sunnyYellowShadow,
                      size: 36,
                    )
                  else
                    const CuteAppleIcon(size: 36, drawNumber: false),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      _title(l10n),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  if (isNewBest) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sunnyYellow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.sunnyYellowShadow,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        l10n.newRecordBadge,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // Stats Row
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _isRankedClear
                              ? AppColors.sunnyYellowShadow
                              : AppColors.boardBorder,
                          width: 2,
                        ),
                      ),
                      child: _isRankedClear
                          ? Column(
                              children: [
                                Text(
                                  l10n.rankedRemainingTime,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    l10n.secondsUnit(
                                      remainingSeconds.toStringAsFixed(2),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.primaryGreenShadow,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${l10n.bestScore}: ${l10n.secondsUnit((bestRankedSeconds > remainingSeconds ? bestRankedSeconds : remainingSeconds).toStringAsFixed(2))}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                Text(
                                  l10n.applesCleared,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mode == GameMode.ranked
                                      ? '$score / 170'
                                      : '$score',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.coralRed,
                                    height: 1.05,
                                  ),
                                ),
                                if (_isRankedFail)
                                  Text(
                                    l10n.rankedNotClearedHint,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textMuted,
                                    ),
                                  )
                                else
                                  Text(
                                    '${l10n.bestScore}: ${bestScore > score ? bestScore : score}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        _MiniStatTile(
                          icon: Icons.local_fire_department_rounded,
                          iconColor: AppColors.berryPurple,
                          label: l10n.maxCombo,
                          value: 'x$maxCombo',
                        ),
                        const SizedBox(height: 8),
                        _MiniStatTile(
                          icon: Icons.auto_awesome_rounded,
                          iconColor: AppColors.skyBlue,
                          label: l10n.multiClears,
                          value: '$multiClears',
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: ArcadeButton(
                      onPressed: onBackToHome,
                      color: AppColors.sunnyYellow,
                      shadowColor: AppColors.sunnyYellowShadow,
                      padding: const EdgeInsets.symmetric(vertical: 11),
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
                  if (mode != GameMode.practice && onOpenRanking != null) ...[
                    const SizedBox(width: 10),
                    ArcadeButton(
                      onPressed: onOpenRanking,
                      color: AppColors.skyBlue,
                      shadowColor: AppColors.skyBlueShadow,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ArcadeButton(
                      onPressed: onPlayAgain,
                      color: AppColors.primaryGreen,
                      shadowColor: AppColors.primaryGreenShadow,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.replay_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.playAgain,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStatTile extends StatelessWidget {
  const _MiniStatTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
