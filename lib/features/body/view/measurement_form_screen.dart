import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/body/bloc/measurement_form_cubit.dart';
import 'package:ultimateworkouttracker/features/body/widgets/measurement_form_groups.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MeasurementFormScreen extends StatelessWidget {
  const MeasurementFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  Widget build(BuildContext context) {
    final settings = context.select<SettingsCubit?, AppSettings>(
      (c) => c?.state ?? const AppSettings(),
    );
    return BlocProvider<MeasurementFormCubit>(
      create: (_) => getIt<MeasurementFormCubit>()..init(entryId: entryId),
      child: _MeasurementFormView(settings: settings),
    );
  }
}

class _MeasurementFormView extends StatefulWidget {
  const _MeasurementFormView({required this.settings});

  final AppSettings settings;

  @override
  State<_MeasurementFormView> createState() => _MeasurementFormViewState();
}

class _MeasurementFormViewState extends State<_MeasurementFormView> {
  final TextEditingController _notesController = TextEditingController();
  bool _notesSeeded = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null && context.mounted) {
      context.read<MeasurementFormCubit>().updateDate(picked);
    }
  }

  Future<void> _handleSave(BuildContext context) async {
    final cubit = context.read<MeasurementFormCubit>();
    final l10n = AppLocalizations.of(context);
    final status = await cubit.save();
    if (!context.mounted) return;

    if (status == FormSaveStatus.saved) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.bodyMeasurementSaved)));
      Navigator.of(context).pop(true);
      return;
    }

    if (status == FormSaveStatus.dateConflict &&
        cubit.state.conflictEntryId != null) {
      final dateShort = AppDateUtils.formatShortDate(cubit.state.date);
      final action = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('An entry for $dateShort already exists.'),
          content: const Text(
            'Do you want to edit the existing entry or replace it?',
          ),
          actions: [
            AppButtonText(
              label: 'Edit existing',
              onPressed: () => Navigator.of(dialogContext).pop('edit'),
            ),
            AppButtonPrimary(
              label: 'Replace',
              expand: false,
              onPressed: () => Navigator.of(dialogContext).pop('replace'),
            ),
          ],
        ),
      );

      if (!context.mounted) return;
      if (action == 'edit') {
        await cubit.init(entryId: cubit.state.conflictEntryId);
        _notesSeeded = false;
      } else if (action == 'replace') {
        final replaced = await cubit.save(replaceOnConflict: true);
        if (replaced == FormSaveStatus.saved && context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.bodyMeasurementSaved)));
          Navigator.of(context).pop(true);
        }
      }
    }
  }

  Future<void> _confirmDiscard(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final discard = await AppConfirmDialog.show(
      context,
      title: l10n.commonDiscardChangesTitle,
      message: l10n.commonDiscardChangesMessage,
      confirmLabel: l10n.commonDiscard,
      isDestructive: true,
    );
    if (discard && context.mounted) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<MeasurementFormCubit, MeasurementFormState>(
      builder: (context, state) {
        final cubit = context.read<MeasurementFormCubit>();
        if (!state.isLoading && !_notesSeeded) {
          _notesController.text = state.notes;
          _notesSeeded = true;
        }

        return PopScope(
          canPop: !state.isDirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmDiscard(context, l10n);
          },
          child: Scaffold(
            appBar: _buildAppBar(context, state, l10n),
            body: AppStateSwitcher(
              child: state.isLoading
                  ? const KeyedSubtree(
                      key: ValueKey('measurement_form_loading'),
                      child: AppScreenSkeleton(layout: AppSkeletonLayout.form),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('measurement_form_loaded'),
                      child: _buildFormBody(context, state, cubit, l10n),
                    ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    MeasurementFormState state,
    AppLocalizations l10n,
  ) {
    return AppBar(
      leading: AppIconButton(
        icon: Icons.close_outlined,
        tooltip: l10n.commonClose,
        onPressed: () {
          if (state.isDirty) {
            _confirmDiscard(context, l10n);
          } else {
            Navigator.of(context).pop(false);
          }
        },
      ),
      title: Text(
        state.isEdit ? l10n.bodyEditMeasurement : l10n.bodyAddMeasurement,
      ),
      actions: [
        AppButtonText(
          label: l10n.commonSave,
          onPressed: () => _handleSave(context),
        ),
      ],
    );
  }

  Widget _buildFormBody(
    BuildContext context,
    MeasurementFormState state,
    MeasurementFormCubit cubit,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
            children: [
              MeasurementFormGroups(
                state: state,
                settings: widget.settings,
                cubit: cubit,
                notesController: _notesController,
                onPickDate: (d) => _pickDate(context, d),
              ),
              if (state.isEdit && state.existingEntry != null) ...[
                AppSizedBox.h16,
                Center(
                  child: AppButtonText(
                    label: 'Delete entry',
                    isDestructive: true,
                    onPressed: () async {
                      final ok = await AppConfirmDialog.show(
                        context,
                        title: 'Delete entry?',
                        message: "This can't be undone.",
                        confirmLabel: l10n.commonDelete,
                        isDestructive: true,
                      );
                      if (ok && context.mounted) {
                        await cubit.deleteEntry(state.existingEntry!.id);
                        if (context.mounted) {
                          Navigator.of(context).pop(true);
                        }
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
            child: AppButtonPrimary(
              label: l10n.commonSave,
              onPressed: () => _handleSave(context),
            ),
          ),
        ),
      ],
    );
  }
}
