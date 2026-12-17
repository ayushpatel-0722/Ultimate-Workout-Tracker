import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/history/bloc/day_detail_cubit.dart';
import 'package:ultimateworkouttracker/features/history/view/exercise_timeline_page.dart';
import 'package:ultimateworkouttracker/features/history/widgets/logged_exercise_card.dart';

class DayDetailPage extends StatelessWidget {
  const DayDetailPage({super.key, this.sessionId, this.date})
    : assert(sessionId != null || date != null);

  final String? sessionId;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DayDetailCubit>(
      create: (_) {
        final cubit = getIt<DayDetailCubit>();
        if (date != null) {
          cubit.loadForDate(date!, initialSessionId: sessionId);
        } else {
          cubit.load(sessionId!);
        }
        return cubit;
      },
      child: const _DayDetailView(),
    );
  }
}

class _DayDetailView extends StatefulWidget {
  const _DayDetailView();

  @override
  State<_DayDetailView> createState() => _DayDetailViewState();
}

class _DayDetailViewState extends State<_DayDetailView> {
  final TextEditingController _notesController = TextEditingController();
  bool _notesSeeded = false;

  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final NumberFormat _intFormat = NumberFormat('#,##0');

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(
    BuildContext context, {
    required bool isStart,
    required DateTime current,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (picked == null || !context.mounted) return;
    final updated = DateTime(
      current.year,
      current.month,
      current.day,
      picked.hour,
      picked.minute,
    );
    context.read<DayDetailCubit>().updateTimes(
      startedAt: isStart ? updated : null,
      completedAt: isStart ? null : updated,
    );
  }

  Future<void> _confirmDelete(BuildContext context, DateTime date) async {
    final scheme = Theme.of(context).colorScheme;
    final dateShort = AppDateUtils.formatFullDate(date);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this workout?'),
        content: Text('All sets from $dateShort will be removed.'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final cubit = context.read<DayDetailCubit>();
      final hadMultiple =
          cubit.state is DayDetailLoaded &&
          (cubit.state as DayDetailLoaded).isMultiSession;
      final deleted = await cubit.deleteSession();
      if (!deleted || !context.mounted) return;
      if (hadMultiple) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Workout session deleted')),
          );
      } else {
        Navigator.of(context).pop(true);
      }
    }
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final discard = await AppConfirmDialog.show(
      context,
      title: 'Discard changes?',
      message: 'Your unsaved edits will be lost.',
      confirmLabel: 'Discard',
      isDestructive: true,
    );
    if (discard && context.mounted) {
      context.read<DayDetailCubit>().cancelEditMode();
    }
  }

  Future<void> _showPrInfoDialog(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.emoji_events_outlined, color: scheme.primary),
            const SizedBox(width: AppDimens.space8),
            const Expanded(child: Text('Personal Record (🏆)')),
          ],
        ),
        content: const Text(
          'The trophy highlights the best working set comparing weight and reps.\n\n'
          '• Weighted sets: compares weight and reps across your sets and past workouts — awarded for a new heaviest weight, more reps at your top weight, or a higher combined reps + weight effort.\n'
          '• Reps / Timed / Cardio: highest reps, longest time, or farthest distance.\n\n'
          'Warm-up sets (W) are excluded.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<DayDetailCubit, DayDetailState>(
      builder: (context, state) {
        final loaded = state is DayDetailLoaded ? state : null;
        final cubit = context.read<DayDetailCubit>();

        if (loaded != null && loaded.isEditing && !_notesSeeded) {
          _notesController.text = loaded.editedNotes;
          _notesSeeded = true;
        } else if (loaded != null && !loaded.isEditing) {
          _notesSeeded = false;
        }

        final titleText = loaded != null
            ? '${AppDateUtils.weekdayName(loaded.detail.startedAt.weekday).substring(0, 3)}, ${AppDateUtils.formatFullDate(loaded.detail.startedAt)}'
            : 'Workout';

        return PopScope(
          canPop: loaded == null || !loaded.isEditing || !loaded.isDirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && loaded != null && loaded.isEditing) {
              _confirmDiscard(context);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              leading: loaded != null && loaded.isEditing
                  ? TextButton(
                      onPressed: () {
                        if (loaded.isDirty) {
                          _confirmDiscard(context);
                        } else {
                          cubit.cancelEditMode();
                        }
                      },
                      child: const Text('Cancel'),
                    )
                  : IconButton(
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).pop(
                        loaded?.hasMutations ?? false,
                      ),
                    ),
              leadingWidth: loaded != null && loaded.isEditing ? 80 : null,
              title: Text(titleText),
              actions: [
                if (loaded != null && loaded.isEditing)
                  TextButton(
                    onPressed: loaded.canSave ? () => cubit.saveEdits() : null,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        color: loaded.canSave
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else if (loaded != null) ...[
                  IconButton(
                    tooltip: 'Edit workout',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: cubit.enterEditMode,
                  ),
                  IconButton(
                    tooltip: 'Delete workout',
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                    onPressed: () =>
                        _confirmDelete(context, loaded.detail.startedAt),
                  ),
                ],
              ],
            ),
            body: AppStateSwitcher(
              child: switch (state) {
                DayDetailLoading() => const KeyedSubtree(
                  key: ValueKey('day_detail_loading'),
                  child: AppScreenSkeleton(layout: AppSkeletonLayout.detail),
                ),
                DayDetailError(:final message) => KeyedSubtree(
                  key: const ValueKey('day_detail_error'),
                  child: AppEmptyState(
                    icon: Icons.error_outline,
                    title: 'Workout not found',
                    subtitle: message,
                  ),
                ),
                DayDetailLoaded() => KeyedSubtree(
                  key: const ValueKey('day_detail_loaded'),
                  child: _buildLoaded(context, state),
                ),
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoaded(BuildContext context, DayDetailLoaded state) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<DayDetailCubit>();
    final detail = state.detail;
    final prCount = detail.exercises
        .expand((e) => e.sets)
        .where((s) => s.isPr)
        .length;

    final timeLine =
        '${_timeFormat.format(detail.startedAt)} → ${_timeFormat.format(detail.completedAt)} · ${detail.hasInvalidTimes ? '—' : DurationFormat.formatWorkoutDuration(detail.duration)}';
    final statsParts = [
      '${detail.exercises.length} ${detail.exercises.length == 1 ? 'exercise' : 'exercises'}',
      '${detail.totalSets} ${detail.totalSets == 1 ? 'set' : 'sets'}',
      if (detail.totalVolumeKg > 0)
        '${_intFormat.format(detail.totalVolumeKg.round())} kg',
      if (detail.totalCalories > 0) '${detail.totalCalories} kcal',
    ];

    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppDimens.pageMargin,
        AppDimens.pageMargin,
        AppDimens.pageMargin,
        AppDimens.pageMargin * 2 + bottomInset,
      ),
      children: [
        if (state.isMultiSession) ...[
          AppStaggeredReveal(
            index: 0,
            child: _buildDayOverviewCard(context, state, scheme),
          ),
          const SizedBox(height: AppDimens.space12),
          AppStaggeredReveal(
            index: 1,
            child: _buildSessionSwitcher(context, state, cubit),
          ),
          const SizedBox(height: AppDimens.space12),
        ],
        AppStateSwitcher(
          child: KeyedSubtree(
            key: ValueKey('session_detail_${detail.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Summary Card
                AppStaggeredReveal(
                  index: state.isMultiSession ? 2 : 0,
                  child: Container(
                    padding: const EdgeInsets.all(AppDimens.space16),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(
                        AppDimens.radiusCard,
                      ),
                      border: Border.all(
                        color: scheme.outlineVariant,
                        width: AppDimens.borderWidth,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                detail.subtitle,
                                style: AppTextStyles.title(scheme.onSurface),
                              ),
                            ),
                            if (!state.isEditing)
                              InkWell(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusPill,
                                ),
                                onTap: () => _showPrInfoDialog(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimens.space8,
                                    vertical: AppDimens.space4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      AppDimens.radiusPill,
                                    ),
                                    border: Border.all(
                                      color: prCount > 0
                                          ? scheme.primary
                                          : scheme.outlineVariant,
                                      width: AppDimens.borderWidth,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (prCount > 0) ...[
                                        Text(
                                          '🏆 $prCount ${prCount == 1 ? 'PR' : 'PRs'}',
                                          style: AppTextStyles.label(
                                            scheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                      ],
                                      Icon(
                                        Icons.info_outline,
                                        size: 16,
                                        color: prCount > 0
                                            ? scheme.primary
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.space4),
                        if (!state.isEditing) ...[
                          Text(
                            timeLine,
                            style: AppTextStyles.numberSmall(
                              scheme.onSurfaceVariant,
                            ),
                          ),
                          if (detail.hasInvalidTimes) ...[
                            const SizedBox(height: AppDimens.space8),
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_outlined,
                                  size: 18,
                                  color: scheme.error,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Check the times',
                                  style: AppTextStyles.smallBody(scheme.error),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: cubit.enterEditMode,
                                  child: const Text('Edit'),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: AppDimens.space8),
                          Text(
                            statsParts.join(' · '),
                            style: AppTextStyles.numberSmall(scheme.onSurface),
                          ),
                          if (detail.notes != null &&
                              detail.notes!.trim().isNotEmpty) ...[
                            const SizedBox(height: AppDimens.space8),
                            Text(
                              '"${detail.notes!.trim()}"',
                              style: AppTextStyles.smallBody(
                                scheme.onSurfaceVariant,
                              ).copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ] else ...[
                          const SizedBox(height: AppDimens.space8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _pickTime(
                                    context,
                                    isStart: true,
                                    current: state.editedStartedAt,
                                  ),
                                  child: Text(
                                    'Start: ${_timeFormat.format(state.editedStartedAt)}',
                                    style: AppTextStyles.numberSmall(
                                      scheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppDimens.space8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _pickTime(
                                    context,
                                    isStart: false,
                                    current: state.editedCompletedAt,
                                  ),
                                  child: Text(
                                    'End: ${_timeFormat.format(state.editedCompletedAt)}',
                                    style: AppTextStyles.numberSmall(
                                      scheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (state.timeError != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              state.timeError!,
                              style: AppTextStyles.smallBody(scheme.error),
                            ),
                          ],
                          const SizedBox(height: AppDimens.space12),
                          TextField(
                            controller: _notesController,
                            maxLines: 2,
                            onChanged: cubit.updateNotes,
                            decoration: const InputDecoration(
                              hintText: 'Workout notes (optional)',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.space12),

                // Logged exercises
                for (var i = 0;
                    i <
                        (state.isEditing
                            ? state.editedExercises.length
                            : detail.exercises.length);
                    i++) ...[
                  AppStaggeredReveal(
                    index: i + (state.isMultiSession ? 3 : 1),
                    child: LoggedExerciseCard(
                      exercise: (state.isEditing
                          ? state.editedExercises
                          : detail.exercises)[i],
                      isEditing: state.isEditing,
                      onTapHeader: () {
                        final ex = (state.isEditing
                            ? state.editedExercises
                            : detail.exercises)[i];
                        Navigator.of(context).push(
                          AppPageRoute<void>(
                            builder: (_) =>
                                ExerciseTimelinePage(exerciseId: ex.exerciseId),
                          ),
                        );
                      },
                      onSetChanged: (s) {
                        final ex = (state.isEditing
                            ? state.editedExercises
                            : detail.exercises)[i];
                        cubit.updateSet(ex.exerciseLogId, s);
                      },
                      onSetDeleted: cubit.deleteSet,
                      onPrInfoTap: () => _showPrInfoDialog(context),
                    ),
                  ),
                  const SizedBox(height: AppDimens.space8),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayOverviewCard(
    BuildContext context,
    DayDetailLoaded state,
    ColorScheme scheme,
  ) {
    final dayParts = [
      '${state.dayTotalExercises} ${state.dayTotalExercises == 1 ? 'exercise' : 'exercises'}',
      '${state.dayTotalSets} ${state.dayTotalSets == 1 ? 'set' : 'sets'}',
      if (state.dayTotalVolumeKg > 0)
        '${_intFormat.format(state.dayTotalVolumeKg.round())} kg',
      if (state.dayTotalCalories > 0) '${state.dayTotalCalories} kcal',
    ];
    final totalPrs = state.dayTotalPrCount;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${state.sessions.length} workouts on this day',
                      style: AppTextStyles.title(scheme.onSurface),
                    ),
                    AppChip(
                      label: DurationFormat.formatWorkoutDuration(
                        state.dayTotalDuration,
                      ),
                      useSecondaryContainer: true,
                    ),
                  ],
                ),
              ),
              if (totalPrs > 0) ...[
                AppSizedBox.w8,
                AppChip(
                  label: '🏆 $totalPrs ${totalPrs == 1 ? 'PR' : 'PRs'}',
                  isOutlined: true,
                ),
              ],
            ],
          ),
          AppSizedBox.h8,
          Text(
            dayParts.join(' · '),
            style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionSwitcher(
    BuildContext context,
    DayDetailLoaded state,
    DayDetailCubit cubit,
  ) {
    return Wrap(
      spacing: AppDimens.space8,
      runSpacing: AppDimens.space8,
      children: [
        for (var i = 0; i < state.sessions.length; i++)
          AppChip(
            label:
                'Session ${i + 1} · ${_timeFormat.format(state.sessions[i].startedAt)}',
            isSelected: state.sessions[i].id == state.detail.id,
            useSecondaryContainer: state.sessions[i].id != state.detail.id,
            onTap: state.isEditing
                ? null
                : () => cubit.selectSession(state.sessions[i].id),
          ),
      ],
    );
  }
}
