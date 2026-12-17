import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_bloc.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_event.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_state.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_cubit.dart';
import 'package:ultimateworkouttracker/features/body/widgets/measurement_tile.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// History tab inside [BodyScreen].
class BodyHistoryTab extends StatelessWidget {
  const BodyHistoryTab({
    super.key,
    required this.state,
    required this.settings,
    required this.onEditEntry,
    required this.onCompareSelected,
  });

  final BodyLoaded state;
  final AppSettings settings;
  final ValueChanged<String> onEditEntry;
  final VoidCallback onCompareSelected;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final bloc = context.read<BodyBloc>();
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.pageMargin),
              sc.setHeight(AppSpacing.sm),
              sc.setWidth(AppSpacing.pageMargin),
              sc.setHeight(AppSpacing.fabClearance),
            ),
            itemCount: state.entries.length,
            separatorBuilder: (_, _) => AppSizedBox.h8,
            itemBuilder: (context, index) {
              final entry = state.entries[index];
              final prev = index + 1 < state.entries.length
                  ? state.entries[index + 1]
                  : null;
              final isSelected = state.selectedIds.contains(entry.id);

              return MeasurementTile(
                entry: entry,
                previous: prev,
                settings: settings,
                selectMode: state.selectMode,
                isSelected: isSelected,
                onTap: () {
                  if (state.selectMode) {
                    bloc.add(ToggleSelect(entry.id));
                  } else {
                    onEditEntry(entry.id);
                  }
                },
                onDelete: () {
                  bloc.add(DeleteMeasurement(entry.id));
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text(l10n.bodyEntryDeleted)),
                    );
                },
              );
            },
          ),
        ),
        if (state.selectMode)
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
              child: AppButtonPrimary(
                label: l10n.bodyCompare,
                onPressed: state.selectedIds.length == 2
                    ? () {
                        final first = state.entries.firstWhere(
                          (e) => e.id == state.selectedIds[0],
                        );
                        final second = state.entries.firstWhere(
                          (e) => e.id == state.selectedIds[1],
                        );
                        context.read<CompareCubit>().selectTwoFromHistory(
                          first,
                          second,
                        );
                        bloc.add(const ToggleSelectMode());
                        onCompareSelected();
                      }
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
