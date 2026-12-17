import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  static const List<({String q, String a})> _items = [
    (
      q: 'Does Gym Tracker work without internet?',
      a: 'Yes. All workouts, routines, exercises, and body logs are stored locally in SQLite on your phone. No account or internet connection is required.',
    ),
    (
      q: 'How do I move my data to a new phone?',
      a: 'Go to Settings → Data Management → Export Data to save a ZIP backup, send it to your new phone, and use Import Data there.',
    ),
    (
      q: 'Will editing my routine change past workouts?',
      a: 'No. Past workouts in History are independent snapshots. Updating or reordering a routine only affects future workouts.',
    ),
    (
      q: 'How are Personal Records (PRs) calculated?',
      a: 'A working set is marked as a PR if it beats your previous best weight, reps at that weight, or estimated 1RM (Epley formula for 1–12 reps). Warm-up sets are excluded.',
    ),
    (
      q: 'Do rest days break my workout streak?',
      a: 'No. Days marked as Rest day in Manage Routines do not break your current or longest streak.',
    ),
    (
      q: 'What happens if I switch between kg and lb?',
      a: 'All weights are stored in kilograms internally and converted cleanly for display, so switching units never loses precision.',
    ),
    (
      q: 'Can I delete a built-in exercise?',
      a: 'Built-in exercises cannot be permanently deleted, but you can archive them so they stay hidden from lists while preserving your history.',
    ),
    (
      q: 'Does importing a backup merge with my current data?',
      a: 'No. To prevent duplicate or broken records, Import validates the backup first and replaces local data only after your confirmation.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          AppDimens.pageMargin,
          AppDimens.pageMargin,
          AppDimens.pageMargin,
          AppDimens.pageMargin * 2 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppDimens.space8),
        itemBuilder: (context, index) {
          final item = _items[index];
          return Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppDimens.borderWidth,
              ),
            ),
            child: Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.space16,
                  vertical: AppDimens.space4,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  AppDimens.space16,
                  0,
                  AppDimens.space16,
                  AppDimens.space16,
                ),
                title: Text(
                  item.q,
                  style: AppTextStyles.body(scheme.onSurface)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                children: [
                  Text(
                    item.a,
                    style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
