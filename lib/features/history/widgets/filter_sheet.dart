import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_filter_cubit.dart';

/// Modal bottom sheet for History filters (Date, Exercise, Category, Time of Day).
class HistoryFilterSheet extends StatefulWidget {
  const HistoryFilterSheet({super.key});

  static Future<HistoryFilter?> show(
    BuildContext context,
    HistoryFilterCubit cubit,
  ) async {
    await cubit.openSheet();
    if (!context.mounted) return null;
    return showModalBottomSheet<HistoryFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const HistoryFilterSheet()),
    );
  }

  @override
  State<HistoryFilterSheet> createState() => _HistoryFilterSheetState();
}

class _HistoryFilterSheetState extends State<HistoryFilterSheet> {
  late final TextEditingController _exerciseController;

  @override
  void initState() {
    super.initState();
    final draft = context.read<HistoryFilterCubit>().state.draft;
    _exerciseController = TextEditingController(text: draft.exerciseName ?? '');
  }

  @override
  void dispose() {
    _exerciseController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomDateRange(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cubit = context.read<HistoryFilterCubit>();
    final draft = cubit.state.draft;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: today,
      initialDateRange: draft.fromDate != null && draft.toDate != null
          ? DateTimeRange(start: draft.fromDate!, end: draft.toDate!)
          : null,
    );
    if (picked != null) {
      cubit.setCustomRange(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<HistoryFilterCubit>();
    final height = MediaQuery.of(context).size.height * 0.85;

    return BlocBuilder<HistoryFilterCubit, HistoryFilterState>(
      builder: (context, state) {
        final draft = state.draft;

        return SizedBox(
          height: height,
          child: Column(
            children: [
              const SizedBox(height: AppDimens.space12),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.pageMargin,
                  AppDimens.space12,
                  AppDimens.space8,
                  AppDimens.space8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filters',
                      style: AppTextStyles.headline(scheme.onSurface),
                    ),
                    TextButton(
                      onPressed: () {
                        _exerciseController.clear();
                        cubit.resetDraft();
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppDimens.pageMargin),
                  children: [
                    // DATE
                    Text(
                      'DATE',
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppDimens.space8),
                    Wrap(
                      spacing: AppDimens.space8,
                      runSpacing: AppDimens.space8,
                      children: [
                        for (final preset in HistoryDatePreset.values)
                          _SelectablePill(
                            label: preset.label,
                            isSelected: draft.datePreset == preset,
                            onTap: () {
                              if (preset == HistoryDatePreset.custom) {
                                _pickCustomDateRange(context);
                              } else {
                                cubit.setDatePreset(preset);
                              }
                            },
                          ),
                      ],
                    ),
                    if (draft.datePreset == HistoryDatePreset.custom &&
                        draft.fromDate != null &&
                        draft.toDate != null) ...[
                      const SizedBox(height: AppDimens.space8),
                      InkWell(
                        onTap: () => _pickCustomDateRange(context),
                        child: Container(
                          padding: const EdgeInsets.all(AppDimens.space12),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusInput,
                            ),
                            border: Border.all(
                              color: scheme.outlineVariant,
                              width: AppDimens.borderWidth,
                            ),
                          ),
                          child: Text(
                            '${AppDateUtils.formatFullDate(draft.fromDate!)} → ${AppDateUtils.formatFullDate(draft.toDate!)}',
                            style: AppTextStyles.numberSmall(scheme.onSurface),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppDimens.space16),

                    // EXERCISE NAME
                    Text(
                      'EXERCISE NAME',
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppDimens.space8),
                    TextField(
                      controller: _exerciseController,
                      onChanged: cubit.searchExerciseAutocomplete,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_outlined),
                        hintText: 'Type exercise name',
                      ),
                    ),
                    if (state.suggestions.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusInput,
                          ),
                          border: Border.all(
                            color: scheme.outlineVariant,
                            width: AppDimens.borderWidth,
                          ),
                        ),
                        child: Column(
                          children: [
                            for (final s in state.suggestions)
                              ListTile(
                                dense: true,
                                title: Text(s.name),
                                trailing: Text(
                                  s.categoryName,
                                  style: AppTextStyles.label(
                                    scheme.onSurfaceVariant,
                                  ),
                                ),
                                onTap: () {
                                  _exerciseController.text = s.name;
                                  cubit.selectExercise(s.id, s.name);
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppDimens.space16),

                    // TYPE / CATEGORY
                    Text(
                      'TYPE / CATEGORY',
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppDimens.space8),
                    Wrap(
                      spacing: AppDimens.space8,
                      runSpacing: AppDimens.space8,
                      children: [
                        for (final cat in state.categories)
                          _SelectablePill(
                            label: cat.name,
                            isSelected: draft.categoryIds.contains(cat.id),
                            onTap: () => cubit.toggleCategory(cat.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.space16),

                    // TIME OF DAY
                    Text(
                      'TIME OF DAY',
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppDimens.space8),
                    Wrap(
                      spacing: AppDimens.space8,
                      runSpacing: AppDimens.space8,
                      children: [
                        for (final tod in TimeOfDayFilter.values)
                          _SelectablePill(
                            label: tod.label,
                            isSelected: draft.timesOfDay.contains(tod),
                            onTap: () => cubit.toggleTimeOfDay(tod),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.pageMargin),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: AppDimens.minTapTarget,
                          child: OutlinedButton(
                            onPressed: () {
                              final cleared = cubit.clearApplied();
                              Navigator.of(context).pop(cleared);
                            },
                            child: const Text('Clear'),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.space12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: AppDimens.minTapTarget,
                          child: ElevatedButton(
                            onPressed: () {
                              final applied = cubit.applyDraft();
                              Navigator.of(context).pop(applied);
                            },
                            child: Text(
                              'Show ${state.matchingCount} ${state.matchingCount == 1 ? 'session' : 'sessions'}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: isSelected ? scheme.primary : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.space12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            border: isSelected
                ? null
                : Border.all(
                    color: scheme.outlineVariant,
                    width: AppDimens.borderWidth,
                  ),
          ),
          child: Text(
            label,
            style:
                AppTextStyles.label(
                  isSelected ? scheme.onPrimary : scheme.onSurface,
                ).copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}
