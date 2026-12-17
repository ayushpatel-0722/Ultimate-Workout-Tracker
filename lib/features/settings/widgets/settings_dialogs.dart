import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/account_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Dialog and bottom-sheet helpers for [SettingsPage].
abstract final class SettingsDialogs {
  static Future<void> showSignInDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final cubit = context.read<AccountCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.drawerOfflineProfile),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: nameCtrl,
              hintText: 'Your name',
              textCapitalization: TextCapitalization.words,
            ),
            AppSizedBox.h12,
            AppTextField(
              controller: emailCtrl,
              hintText: 'Email (optional)',
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          AppButtonText(
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButtonPrimary(
            label: l10n.commonSave,
            expand: false,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true && nameCtrl.text.trim().isNotEmpty) {
      await cubit.signInWithProfile(
        name: nameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
      );
    }
    nameCtrl.dispose();
    emailCtrl.dispose();
  }

  static Future<void> handleDeleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final accountCubit = context.read<AccountCubit>();
    final settingsCubit = context.read<SettingsCubit>();

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Delete account?',
      message: 'This removes your signed-in profile.',
      confirmLabel: 'Delete account',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await accountCubit.deleteAccount();
    if (!context.mounted) return;

    final deleteLocal = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Also delete local data on this phone?'),
        actions: [
          AppButtonOutlined(
            label: 'Keep',
            expand: false,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButtonPrimary(
            label: l10n.commonDelete,
            expand: false,
            isDestructive: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (deleteLocal == true && context.mounted) {
      await settingsCubit.resetAllData();
    }
  }

  static Future<void> pickFirstDayOfWeek(
    BuildContext context,
    int current,
  ) async {
    final sc = SizeConfig.instance;
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(sc.radius(AppSpacing.sheetTopRadius)),
        ),
      ),
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return AppBottomSheetShell(
          title: l10n.settingsFirstDayOfWeek,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final day in [1, 7, 6])
                AppListTile(
                  title: AppDateUtils.weekdayName(day),
                  trailing: day == current
                      ? Icon(Icons.check, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(day),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && context.mounted) {
      context.read<SettingsCubit>().setFirstDayOfWeek(picked);
    }
  }

  static Future<void> pickBodyGoal(BuildContext context, String current) async {
    final sc = SizeConfig.instance;
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(sc.radius(AppSpacing.sheetTopRadius)),
        ),
      ),
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return AppBottomSheetShell(
          title: l10n.settingsBodyGoal,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final goal in ['Lose fat', 'Build muscle', 'Maintain'])
                AppListTile(
                  title: goal,
                  trailing: goal == current
                      ? Icon(Icons.check, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(goal),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && context.mounted) {
      context.read<SettingsCubit>().setBodyGoal(picked);
    }
  }

  static Future<void> handleResetAllData(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final step1 = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset all data?'),
        content: const Text(
          'All workouts, custom exercises, routines, and body entries will be permanently deleted.',
        ),
        actions: [
          AppButtonText(
            label: 'Export first',
            onPressed: () => Navigator.of(dialogContext).pop('export'),
          ),
          AppButtonText(
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(dialogContext).pop('cancel'),
          ),
          AppButtonText(
            label: 'Continue',
            isDestructive: true,
            onPressed: () => Navigator.of(dialogContext).pop('continue'),
          ),
        ],
      ),
    );

    if (!context.mounted) return;
    if (step1 == 'export') {
      Navigator.of(context).pushNamed(AppRoutes.dataManagement);
      return;
    }
    if (step1 != 'continue') return;

    final confirmCtrl = TextEditingController();
    final canDeleteNotifier = ValueNotifier<bool>(false);
    final step2 = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm reset'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Type RESET to enable deletion.'),
            AppSizedBox.h12,
            AppTextField(
              controller: confirmCtrl,
              hintText: 'RESET',
              onChanged: (val) =>
                  canDeleteNotifier.value = val.trim() == 'RESET',
            ),
          ],
        ),
        actions: [
          AppButtonText(
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: canDeleteNotifier,
            builder: (_, canDelete, _) => AppButtonPrimary(
              label: 'Delete everything',
              expand: false,
              isDestructive: true,
              onPressed: canDelete
                  ? () => Navigator.of(dialogContext).pop(true)
                  : null,
            ),
          ),
        ],
      ),
    );
    confirmCtrl.dispose();
    canDeleteNotifier.dispose();

    if (step2 == true && context.mounted) {
      await context.read<SettingsCubit>().resetAllData();
      if (context.mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    }
  }
}
