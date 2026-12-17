import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  static const List<({String title, String body, IconData icon})> _sections = [
    (
      title: 'Plan your week',
      body: 'Open Manage Routines from the drawer to assign exercises to Monday–Sunday, mark rest days, or load a starter template.',
      icon: Icons.calendar_month_outlined,
    ),
    (
      title: 'Log a workout',
      body: 'On Home, tap any exercise to expand its set table. Empty boxes show your last session’s numbers as hints—just tap the tick when done.',
      icon: Icons.fitness_center_outlined,
    ),
    (
      title: 'Timed exercises',
      body: 'Cardio and timed sets include a built-in timer and distance/speed/calories fields tailored to the exercise tracking type.',
      icon: Icons.timer_outlined,
    ),
    (
      title: 'History',
      body: 'Review past workouts in List or Calendar view, filter by category or date, edit sets if needed, and track PRs on the Exercise timeline.',
      icon: Icons.history_outlined,
    ),
    (
      title: 'My Body',
      body: 'Log body weight, BMI, and optional tape or scale measurements. Customize which groups appear in Settings → My Body.',
      icon: Icons.monitor_weight_outlined,
    ),
    (
      title: 'Backups',
      body: 'Everything is stored offline on your phone. Use Settings → Data Management to export a ZIP of CSV files and restore anytime.',
      icon: Icons.storage_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('How to use this app')),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          AppDimens.pageMargin,
          AppDimens.pageMargin,
          AppDimens.pageMargin,
          AppDimens.pageMargin * 2 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: _sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppDimens.space12),
        itemBuilder: (context, index) {
          final section = _sections[index];
          return Container(
            padding: const EdgeInsets.all(AppDimens.space16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppDimens.borderWidth,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(section.icon, color: scheme.primary),
                const SizedBox(width: AppDimens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.title,
                        style: AppTextStyles.title(scheme.onSurface),
                      ),
                      const SizedBox(height: AppDimens.space4),
                      Text(
                        section.body,
                        style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
