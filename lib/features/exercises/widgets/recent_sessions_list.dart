import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Recent sessions list on Exercise Detail: "12 Dec 2026 · 4 × 8 @ 75 kg".
class RecentSessionsList extends StatelessWidget {
  const RecentSessionsList({
    super.key,
    required this.sessions,
    required this.onSessionTap,
  });

  final List<ExerciseSessionSummary> sessions;
  final ValueChanged<String> onSessionTap;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.lg),
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.sm),
            ),
            child: Text(
              l10n.exercisesRecentSessions,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (sessions.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                sc.setWidth(AppSpacing.lg),
                sc.setHeight(AppSpacing.sm),
                sc.setWidth(AppSpacing.lg),
                sc.setHeight(AppSpacing.lg),
              ),
              child: Text(
                'No logged sessions yet.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var i = 0; i < sessions.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _buildSessionRow(context, sessions[i], scheme, sc),
            ],
        ],
      ),
    );
  }

  Widget _buildSessionRow(
    BuildContext context,
    ExerciseSessionSummary session,
    ColorScheme scheme,
    SizeConfig sc,
  ) {
    return InkWell(
      onTap: () => onSessionTap(session.sessionId),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: sc.minTapTarget),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sc.setWidth(AppSpacing.lg),
            vertical: sc.setHeight(AppSpacing.md),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  session.summary,
                  style: AppTextStyles.numberSmall(scheme.onSurface),
                ),
              ),
              if (session.isPr) ...[
                Icon(
                  Icons.emoji_events_outlined,
                  size: sc.setWidth(AppSpacing.smallIconSize),
                  color: scheme.primary,
                ),
                AppSizedBox.w8,
              ],
              Icon(
                Icons.chevron_right_outlined,
                size: sc.setWidth(AppSpacing.iconSize),
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
