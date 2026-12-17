import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

/// Past session row in ExerciseTimelinePage.
class TimelineSessionTile extends StatelessWidget {
  const TimelineSessionTile({
    super.key,
    required this.session,
    required this.onTap,
  });

  final TimelineSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.summary,
                      style: AppTextStyles.numberSmall(scheme.onSurface),
                    ),
                    if (session.isPr) ...[
                      AppSizedBox.h2,
                      Text(
                        session.topValueLabel != null
                            ? '${session.topValueLabel} 🏆'
                            : 'PR 🏆',
                        style: AppTextStyles.numberSmall(scheme.primary),
                      ),
                    ],
                  ],
                ),
              ),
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
