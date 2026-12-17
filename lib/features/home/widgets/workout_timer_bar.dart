import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class WorkoutTimerBar extends StatelessWidget {
  const WorkoutTimerBar({
    super.key,
    required this.isRunning,
    required this.elapsedSeconds,
    required this.startedAtLabel,
    required this.exerciseCount,
    required this.estimatedMinutes,
    required this.onToggle,
  });

  final bool isRunning;
  final int elapsedSeconds;
  final String startedAtLabel;
  final int exerciseCount;
  final int estimatedMinutes;
  final VoidCallback onToggle;

  String _formatHms(int totalSeconds) {
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final l10n = AppLocalizations.of(context);
    final exWord = exerciseCount == 1 ? 'exercise' : 'exercises';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: Row(
              key: ValueKey(isRunning),
              children: [
                _buildIconTile(scheme, appColors, sc),
                AppSizedBox.w12,
                Expanded(
                  child: isRunning
                      ? _buildRunningInfo(scheme)
                      : _buildReadyInfo(scheme, exWord),
                ),
                AppSizedBox.w8,
                _buildStatusBadge(scheme, appColors, sc),
              ],
            ),
          ),
          AppSizedBox.h16,
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: isRunning
                ? AppButtonOutlined(
                    key: const ValueKey('stop_btn'),
                    label: l10n.homeStopWorkout,
                    usePrimaryColor: true,
                    onPressed: onToggle,
                  )
                : AppButtonPrimary(
                    key: const ValueKey('start_btn'),
                    label: l10n.homeStartWorkout,
                    onPressed: onToggle,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconTile(
    ColorScheme scheme,
    AppColorsExtension appColors,
    SizeConfig sc,
  ) {
    final size = sc.setWidth(44);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isRunning
            ? appColors.successContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
        border: Border.all(
          color: isRunning ? appColors.success : scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.timer_outlined,
        size: sc.setWidth(AppSpacing.iconSize),
        color: isRunning ? appColors.success : scheme.primary,
      ),
    );
  }

  Widget _buildReadyInfo(ColorScheme scheme, String exWord) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ready to train',
          style: AppTextStyles.title(scheme.onSurface),
        ),
        AppSizedBox.h2,
        Text(
          '$exerciseCount $exWord · ~$estimatedMinutes min',
          style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildRunningInfo(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatHms(elapsedSeconds),
          style: AppTextStyles.timerLarge(scheme.onSurface),
        ),
        AppSizedBox.h2,
        Text(
          startedAtLabel,
          style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(
    ColorScheme scheme,
    AppColorsExtension appColors,
    SizeConfig sc,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.md),
        vertical: sc.setHeight(6),
      ),
      decoration: BoxDecoration(
        color: isRunning
            ? appColors.successContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.pillRadius)),
        border: Border.all(
          color: isRunning ? appColors.success : scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Text(
        isRunning ? 'Running' : 'Not started',
        style: AppTextStyles.label(
          isRunning ? appColors.success : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
