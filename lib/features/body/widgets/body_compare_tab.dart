import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_state.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_cubit.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_state.dart';
import 'package:ultimateworkouttracker/features/body/widgets/compare_entry_picker.dart';
import 'package:ultimateworkouttracker/features/body/widgets/compare_preset_chips.dart';
import 'package:ultimateworkouttracker/features/body/widgets/compare_summary.dart';
import 'package:ultimateworkouttracker/features/body/widgets/compare_table.dart';

/// Compare tab inside [BodyScreen].
class BodyCompareTab extends StatelessWidget {
  const BodyCompareTab({
    super.key,
    required this.state,
    required this.settings,
    required this.compareShareKey,
  });

  final BodyLoaded state;
  final AppSettings settings;
  final GlobalKey compareShareKey;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocBuilder<CompareCubit, CompareState>(
      builder: (context, compareState) {
        final cubit = context.read<CompareCubit>();
        if (compareState.disabledReason != null) {
          return Padding(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
            child: Center(
              child: AppCard(
                child: Text(
                  compareState.disabledReason!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }

        return ListView(
          padding: EdgeInsets.fromLTRB(
            sc.setWidth(AppSpacing.pageMargin),
            sc.setHeight(AppSpacing.sm),
            sc.setWidth(AppSpacing.pageMargin),
            sc.setHeight(AppSpacing.fabClearance),
          ),
          children: [
            ComparePresetChips(
              selected: compareState.preset,
              onSelected: cubit.selectPreset,
            ),
            AppSizedBox.h12,
            if (compareState.entryA != null && compareState.entryB != null)
              CompareEntryPicker(
                entryA: compareState.entryA!,
                entryB: compareState.entryB!,
                days: compareState.days,
                allEntries: state.entries,
                weightUnit: settings.weightUnit,
                onPickA: cubit.selectEntryA,
                onPickB: cubit.selectEntryB,
                onSwap: cubit.swap,
              ),
            if (compareState.infoMessage != null) ...[
              AppSizedBox.h8,
              AppCard(
                borderColor: scheme.primary,
                padding: EdgeInsets.all(sc.setWidth(AppSpacing.md)),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: sc.setWidth(AppSpacing.smallIconSize),
                      color: scheme.primary,
                    ),
                    AppSizedBox.w8,
                    Expanded(
                      child: Text(
                        compareState.infoMessage!,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            AppSizedBox.h12,
            RepaintBoundary(
              key: compareShareKey,
              child: Container(
                color: scheme.surface,
                child: Column(
                  children: [
                    CompareSummaryCard(
                      state: compareState,
                      weightUnit: settings.weightUnit,
                      bodyGoal: settings.bodyGoal,
                    ),
                    AppSizedBox.h12,
                    CompareTable(
                      groups: compareState.groups,
                      notMeasuredInBoth: compareState.notMeasuredInBoth,
                      weightUnit: settings.weightUnit,
                      heightUnit: settings.heightUnit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
