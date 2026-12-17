import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_form_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/exercise_form.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class ExerciseFormPage extends StatelessWidget {
  const ExerciseFormPage({
    super.key,
    this.exerciseId,
    this.initialCategoryId,
    this.initialName,
  });

  final String? exerciseId;
  final String? initialCategoryId;
  final String? initialName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExerciseFormCubit>(
      create: (_) => getIt<ExerciseFormCubit>()
        ..init(
          exerciseId: exerciseId,
          initialCategoryId: initialCategoryId,
          initialName: initialName,
        ),
      child: const _ExerciseFormView(),
    );
  }
}

class _ExerciseFormView extends StatelessWidget {
  const _ExerciseFormView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ExerciseFormCubit, ExerciseFormState>(
      builder: (context, state) {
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
                      key: ValueKey('ex_form_loading'),
                      child: AppScreenSkeleton(layout: AppSkeletonLayout.form),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('ex_form_loaded'),
                      child: ExerciseForm(
                        state: state,
                        onSave: () => _handleSave(context),
                        onArchive: () => _handleArchive(context),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    ExerciseFormState state,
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
            Navigator.of(context).pop();
          }
        },
      ),
      title: Text(
        state.isEdit ? l10n.exercisesEditTitle : l10n.exercisesNewTitle,
      ),
      actions: [
        AppButtonText(
          label: l10n.commonSave,
          onPressed: state.isValid ? () => _handleSave(context) : null,
        ),
      ],
    );
  }

  Future<void> _handleSave(BuildContext context) async {
    final cubit = context.read<ExerciseFormCubit>();
    final isEdit = cubit.state.isEdit;
    final name = cubit.state.name.trim();
    final savedId = await cubit.save();
    if (savedId != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(isEdit ? 'Changes saved' : '$name added')),
        );
      Navigator.of(context).pop(savedId);
    }
  }

  Future<void> _handleArchive(BuildContext context) async {
    final cubit = context.read<ExerciseFormCubit>();
    await cubit.archive();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Exercise archived')));
      Navigator.of(context).pop(cubit.state.existingExercise?.id);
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
      Navigator.of(context).pop();
    }
  }
}
