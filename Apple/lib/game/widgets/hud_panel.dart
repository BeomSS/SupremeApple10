import 'package:apple_game/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../logic/game_controller.dart';
import '../models/game_mode.dart';
import 'apple_painter.dart';
import 'arcade_button.dart';

/// Adaptive HUD:
/// - `isSideRail == true`: compact right-side panel for wide phones (maximizes board height)
/// - `isSideRail == false`: sleek top bar for iPads/tablets (maximizes board width)
class GameHudPanel extends StatelessWidget {
  const GameHudPanel({
    super.key,
    required this.controller,
    required this.bestScore,
    this.rankedBestSeconds = 0.0,
    required this.isSideRail,
    required this.onHomeTap,
    required this.onResetTap,
    required this.onSettingsTap,
    required this.onHintTap,
  });

  final GameController controller;
  final int bestScore;
  final double rankedBestSeconds;
  final bool isSideRail;
  final VoidCallback onHomeTap;
  final VoidCallback onResetTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onHintTap;

  String _formatClassicTime(double seconds) {
    final total = seconds.ceil().clamp(0, 999);
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String _formatRankedTime(double seconds) {
    final clamped = seconds.clamp(0.0, 999.9);
    if (clamped >= 60.0) {
      final m = clamped ~/ 60;
      final rem = clamped - m * 60;
      final s = rem.toStringAsFixed(1).padLeft(4, '0');
      return '$m:$s';
    }
    return '${clamped.toStringAsFixed(1)}s';
  }

  Color _timerColor() {
    if (controller.isOvertimeBonus) return AppColors.sunnyYellowShadow;
    final fraction = controller.timeFraction;
    if (fraction > 0.35) return AppColors.primaryGreen;
    if (fraction > 0.15) return AppColors.sunnyYellow;
    return AppColors.coralRed;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (isSideRail) {
          return _buildSideRail(context);
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 700) {
              return _buildCompactTopBar(context);
            }
            return _buildTopBar(context);
          },
        );
      },
    );
  }

  /// Right-side vertical rail for iPhones & wide landscape phones.
  Widget _buildSideRail(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTimed = controller.isTimedMode;
    final isRanked = controller.mode == GameMode.ranked;
    final timerColor = _timerColor();

    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardCream.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRanked ? AppColors.sunnyYellowShadow : AppColors.boardBorder,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: (isRanked
                    ? AppColors.sunnyYellowShadow
                    : AppColors.boardOuterRim)
                .withValues(alpha: 0.28),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top utility row (Home + Settings)
          Row(
            children: [
              Expanded(
                child: _MiniIconButton(
                  icon: Icons.home_rounded,
                  color: AppColors.sunnyYellow,
                  shadowColor: AppColors.sunnyYellowShadow,
                  onPressed: onHomeTap,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MiniIconButton(
                  icon: Icons.settings_rounded,
                  color: AppColors.skyBlue,
                  shadowColor: AppColors.skyBlueShadow,
                  onPressed: onSettingsTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Score / Remaining Apples Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder, width: 2),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isRanked ? Icons.emoji_events_rounded : Icons.circle,
                      size: isRanked ? 15 : 0,
                      color: AppColors.sunnyYellowShadow,
                    ),
                    if (!isRanked)
                      const CuteAppleIcon(size: 16, drawNumber: false),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isRanked ? l10n.remainingApples : l10n.score,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Text(
                    isRanked
                        ? '${controller.remainingApples}'
                        : '${controller.score}',
                    key: ValueKey(
                      isRanked ? controller.remainingApples : controller.score,
                    ),
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      color: isRanked
                          ? AppColors.berryPurpleShadow
                          : AppColors.coralRed,
                      height: 1.1,
                    ),
                  ),
                ),
                Text(
                  isRanked
                      ? (rankedBestSeconds > 0
                          ? '${l10n.bestScore} ${rankedBestSeconds.toStringAsFixed(1)}s'
                          : '${controller.score}/170')
                      : '${l10n.bestScore} ${bestScore > controller.score ? bestScore : controller.score}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          // Live Combo Indicator
          if (controller.combo >= 2) ...[
            const SizedBox(height: 6),
            _ComboChip(
              combo: controller.combo,
              fraction: controller.comboRemainingFraction,
              compact: true,
            ),
          ],

          const SizedBox(height: 6),

          // Middle area: Vertical Timer Bar (Classic / Ranked) OR Practice Tools
          Expanded(
            child: isTimed
                ? Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isRanked
                              ? _formatRankedTime(controller.remainingSeconds)
                              : _formatClassicTime(controller.remainingSeconds),
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: controller.isUrgentTime
                                ? AppColors.coralRed
                                : (controller.isOvertimeBonus
                                    ? AppColors.sunnyYellowShadow
                                    : AppColors.textDark),
                          ),
                        ),
                      ),
                      if (isRanked && controller.lastBonusSeconds > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: Text(
                              l10n.bonusSecondsText(
                                controller.lastBonusSeconds.toStringAsFixed(1),
                              ),
                              key: ValueKey(controller.bonusFlashRevision),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryGreenShadow,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Container(
                          width: 24,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F0DC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.cardBorder,
                              width: 2,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: controller.timeFraction,
                              widthFactor: 1.0,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 100),
                                decoration: BoxDecoration(
                                  color: timerColor,
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color.lerp(
                                        timerColor,
                                        Colors.white,
                                        0.25,
                                      )!,
                                      timerColor,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.meadowLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.boardBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                l10n.practiceNoLimitBadge,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryGreenShadow,
                                ),
                              ),
                              Text(
                                '${l10n.remainingMoves} ${controller.availableMoveCount}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        _RailToolButton(
                          icon: Icons.lightbulb_rounded,
                          label: l10n.hint,
                          color: AppColors.sunnyYellow,
                          shadowColor: AppColors.sunnyYellowShadow,
                          onPressed: onHintTap,
                        ),
                        const SizedBox(height: 6),
                        _RailToolButton(
                          icon: Icons.undo_rounded,
                          label: l10n.undo,
                          color: AppColors.skyBlue,
                          shadowColor: AppColors.skyBlueShadow,
                          enabled: controller.canUndo,
                          onPressed: controller.undo,
                        ),
                        const SizedBox(height: 6),
                        _RailToolButton(
                          icon: Icons.shuffle_rounded,
                          label: l10n.shuffle,
                          color: AppColors.berryPurple,
                          shadowColor: AppColors.berryPurpleShadow,
                          enabled: controller.canShuffle,
                          onPressed: controller.shuffleRemaining,
                        ),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 8),

          // Bottom Reset Button
          _RailToolButton(
            icon: Icons.refresh_rounded,
            label: l10n.reset,
            color: AppColors.primaryGreen,
            shadowColor: AppColors.primaryGreenShadow,
            onPressed: onResetTap,
          ),
        ],
      ),
    );
  }

  /// Compact 2-row top HUD for portrait phones (narrow width < 700px).
  Widget _buildCompactTopBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTimed = controller.isTimedMode;
    final isRanked = controller.mode == GameMode.ranked;
    final timerColor = _timerColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardCream.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isRanked ? AppColors.sunnyYellowShadow : AppColors.boardBorder,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: (isRanked
                    ? AppColors.sunnyYellowShadow
                    : AppColors.boardOuterRim)
                .withValues(alpha: 0.25),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Home + Score/Best Pill + Reset + Settings
          Row(
            children: [
              _MiniIconButton(
                icon: Icons.home_rounded,
                color: AppColors.sunnyYellow,
                shadowColor: AppColors.sunnyYellowShadow,
                onPressed: onHomeTap,
                size: 36,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: AppColors.cardBorder, width: 1.8),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isRanked)
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: AppColors.sunnyYellowShadow,
                            size: 20,
                          )
                        else
                          const CuteAppleIcon(size: 20, drawNumber: false),
                        const SizedBox(width: 6),
                        Text(
                          isRanked ? l10n.remainingApples : l10n.score,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isRanked
                              ? '${controller.remainingApples}'
                              : '${controller.score}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isRanked
                                ? AppColors.berryPurpleShadow
                                : AppColors.coralRed,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 1.5,
                          height: 18,
                          color: AppColors.cardBorder,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.bestScore,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isRanked
                              ? (rankedBestSeconds > 0
                                  ? '${rankedBestSeconds.toStringAsFixed(1)}s'
                                  : '--')
                              : '${bestScore > controller.score ? bestScore : controller.score}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _MiniIconButton(
                icon: Icons.refresh_rounded,
                color: AppColors.primaryGreen,
                shadowColor: AppColors.primaryGreenShadow,
                onPressed: onResetTap,
                size: 36,
              ),
              const SizedBox(width: 6),
              _MiniIconButton(
                icon: Icons.settings_rounded,
                color: AppColors.skyBlue,
                shadowColor: AppColors.skyBlueShadow,
                onPressed: onSettingsTap,
                size: 36,
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Row 2: Fixed-height slot so combo/bonus badges never shift the board vertically
          SizedBox(
            height: 34,
            child: isTimed
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_rounded,
                        color: controller.isUrgentTime
                            ? AppColors.coralRed
                            : (controller.isOvertimeBonus
                                ? AppColors.sunnyYellowShadow
                                : AppColors.primaryGreenShadow),
                        size: 19,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isRanked
                            ? _formatRankedTime(controller.remainingSeconds)
                            : _formatClassicTime(controller.remainingSeconds),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: controller.isUrgentTime
                              ? AppColors.coralRed
                              : (controller.isOvertimeBonus
                                  ? AppColors.sunnyYellowShadow
                                  : AppColors.textDark),
                        ),
                      ),
                      if (isRanked && controller.lastBonusSeconds > 0) ...[
                        const SizedBox(width: 5),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Container(
                            key: ValueKey(controller.bonusFlashRevision),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              l10n.bonusSecondsText(
                                controller.lastBonusSeconds.toStringAsFixed(1),
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryGreenShadow,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 16,
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F0DC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.cardBorder,
                              width: 1.8,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: controller.timeFraction,
                              heightFactor: 1.0,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 100),
                                decoration: BoxDecoration(
                                  color: timerColor,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (controller.combo >= 2) ...[
                        const SizedBox(width: 7),
                        _ComboChip(
                          combo: controller.combo,
                          fraction: controller.comboRemainingFraction,
                          compact: true,
                        ),
                      ],
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.meadowLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.boardBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${l10n.remainingMoves} ${controller.availableMoveCount}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryGreenShadow,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _RailToolButton(
                          icon: Icons.lightbulb_rounded,
                          label: l10n.hint,
                          color: AppColors.sunnyYellow,
                          shadowColor: AppColors.sunnyYellowShadow,
                          onPressed: onHintTap,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _RailToolButton(
                          icon: Icons.undo_rounded,
                          label: l10n.undo,
                          color: AppColors.skyBlue,
                          shadowColor: AppColors.skyBlueShadow,
                          enabled: controller.canUndo,
                          onPressed: controller.undo,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _RailToolButton(
                          icon: Icons.shuffle_rounded,
                          label: l10n.shuffle,
                          color: AppColors.berryPurple,
                          shadowColor: AppColors.berryPurpleShadow,
                          enabled: controller.canShuffle,
                          onPressed: controller.shuffleRemaining,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// Sleek top bar for iPads & tablets (gives full horizontal width to the board).
  Widget _buildTopBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTimed = controller.isTimedMode;
    final isRanked = controller.mode == GameMode.ranked;
    final timerColor = _timerColor();

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardCream.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRanked ? AppColors.sunnyYellowShadow : AppColors.boardBorder,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: (isRanked
                    ? AppColors.sunnyYellowShadow
                    : AppColors.boardOuterRim)
                .withValues(alpha: 0.25),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _MiniIconButton(
            icon: Icons.home_rounded,
            color: AppColors.sunnyYellow,
            shadowColor: AppColors.sunnyYellowShadow,
            onPressed: onHomeTap,
            size: 42,
          ),
          const SizedBox(width: 12),

          // Score / Remaining Apples Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isRanked)
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.sunnyYellowShadow,
                    size: 24,
                  )
                else
                  const CuteAppleIcon(size: 24, drawNumber: false),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isRanked ? l10n.remainingApples : l10n.score,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMuted,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      isRanked
                          ? '${controller.remainingApples}'
                          : '${controller.score}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: isRanked
                            ? AppColors.berryPurpleShadow
                            : AppColors.coralRed,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Container(width: 1.5, height: 26, color: AppColors.cardBorder),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.bestScore,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMuted,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      isRanked
                          ? (rankedBestSeconds > 0
                              ? '${rankedBestSeconds.toStringAsFixed(1)}s'
                              : '--')
                          : '${bestScore > controller.score ? bestScore : controller.score}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Middle: Horizontal Timer Bar (Classic/Ranked) OR Practice Controls
          Expanded(
            child: isTimed
                ? Row(
                    children: [
                      Icon(
                        Icons.timer_rounded,
                        color: controller.isUrgentTime
                            ? AppColors.coralRed
                            : (controller.isOvertimeBonus
                                ? AppColors.sunnyYellowShadow
                                : AppColors.primaryGreenShadow),
                        size: 24,
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: isRanked ? 68 : 48,
                        child: Text(
                          isRanked
                              ? _formatRankedTime(controller.remainingSeconds)
                              : _formatClassicTime(controller.remainingSeconds),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: controller.isUrgentTime
                                ? AppColors.coralRed
                                : (controller.isOvertimeBonus
                                    ? AppColors.sunnyYellowShadow
                                    : AppColors.textDark),
                          ),
                        ),
                      ),
                      if (isRanked && controller.lastBonusSeconds > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            l10n.bonusSecondsText(
                              controller.lastBonusSeconds.toStringAsFixed(1),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryGreenShadow,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 20,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F0DC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.cardBorder,
                              width: 2,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: controller.timeFraction,
                              heightFactor: 1.0,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 100),
                                decoration: BoxDecoration(
                                  color: timerColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.meadowLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.boardBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${l10n.practiceNoLimitBadge} · ${l10n.remainingMoves} ${controller.availableMoveCount}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryGreenShadow,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _TopToolButton(
                        icon: Icons.lightbulb_rounded,
                        label: l10n.hint,
                        color: AppColors.sunnyYellow,
                        shadowColor: AppColors.sunnyYellowShadow,
                        onPressed: onHintTap,
                      ),
                      const SizedBox(width: 8),
                      _TopToolButton(
                        icon: Icons.undo_rounded,
                        label: l10n.undo,
                        color: AppColors.skyBlue,
                        shadowColor: AppColors.skyBlueShadow,
                        enabled: controller.canUndo,
                        onPressed: controller.undo,
                      ),
                      const SizedBox(width: 8),
                      _TopToolButton(
                        icon: Icons.shuffle_rounded,
                        label: l10n.shuffle,
                        color: AppColors.berryPurple,
                        shadowColor: AppColors.berryPurpleShadow,
                        enabled: controller.canShuffle,
                        onPressed: controller.shuffleRemaining,
                      ),
                    ],
                  ),
          ),

          if (controller.combo >= 2) ...[
            const SizedBox(width: 10),
            _ComboChip(
              combo: controller.combo,
              fraction: controller.comboRemainingFraction,
              compact: false,
            ),
          ],

          const SizedBox(width: 10),

          _TopToolButton(
            icon: Icons.refresh_rounded,
            label: l10n.reset,
            color: AppColors.primaryGreen,
            shadowColor: AppColors.primaryGreenShadow,
            onPressed: onResetTap,
          ),
          const SizedBox(width: 8),
          _MiniIconButton(
            icon: Icons.settings_rounded,
            color: AppColors.skyBlue,
            shadowColor: AppColors.skyBlueShadow,
            onPressed: onSettingsTap,
            size: 42,
          ),
        ],
      ),
    );
  }
}

class _ComboChip extends StatelessWidget {
  const _ComboChip({
    required this.combo,
    required this.fraction,
    required this.compact,
  });

  final int combo;
  final double fraction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = combo >= 5
        ? AppColors.coralRed
        : (combo >= 3 ? AppColors.berryPurple : AppColors.sunnyYellowShadow);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'x$combo COMBO',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 10.5 : 12,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            width: compact ? 74 : 68,
            height: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: fraction.clamp(0.0, 1.0),
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.color,
    required this.shadowColor,
    required this.onPressed,
    this.size = 38,
  });

  final IconData icon;
  final Color color;
  final Color shadowColor;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: ArcadeButton(
        onPressed: onPressed,
        color: color,
        shadowColor: shadowColor,
        borderRadius: 12,
        depth: 3,
        padding: EdgeInsets.zero,
        child: Center(
          child: Icon(icon, color: Colors.white, size: size * 0.54),
        ),
      ),
    );
  }
}

class _RailToolButton extends StatelessWidget {
  const _RailToolButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.shadowColor,
    required this.onPressed,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color shadowColor;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ArcadeButton(
        onPressed: onPressed,
        color: color,
        shadowColor: shadowColor,
        enabled: enabled,
        borderRadius: 12,
        depth: 3,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopToolButton extends StatelessWidget {
  const _TopToolButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.shadowColor,
    required this.onPressed,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color shadowColor;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ArcadeButton(
      onPressed: onPressed,
      color: color,
      shadowColor: shadowColor,
      enabled: enabled,
      borderRadius: 13,
      depth: 3.5,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
