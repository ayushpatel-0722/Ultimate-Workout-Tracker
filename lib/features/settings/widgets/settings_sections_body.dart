import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/health/data/repositories/health_repository.dart';
import 'package:ultimateworkouttracker/features/onboarding/view/onboarding_screen.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/view/faq_page.dart';
import 'package:ultimateworkouttracker/features/settings/view/guide_page.dart';
import 'package:ultimateworkouttracker/features/settings/view/measurement_fields_page.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/segmented_setting.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_dialogs.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_section.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_tile.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/switch_setting.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Workout, My Body, Data, and Help & Support sections for [SettingsPage].
class SettingsSectionsBody extends StatelessWidget {
  const SettingsSectionsBody({super.key, required this.settings});

  final AppSettings settings;

  static final Future<PackageInfo> _packageInfoFuture =
      PackageInfo.fromPlatform().catchError(
        (_) => PackageInfo(
          appName: 'Gym Tracker',
          packageName: '',
          version: AppConstants.defaultAppVersion,
          buildNumber: '1',
        ),
      );

  Widget _trailingValue(ColorScheme scheme, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.chevron_right_outlined,
          size: 20,
          color: scheme.onSurfaceVariant,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildWorkoutSection(context, l10n),
        _buildMyBodySection(context, l10n),
        _buildHealthSection(context),
        _buildDataSection(context, l10n),
        _buildHelpSection(context, l10n),
      ],
    );
  }

  Widget _buildWorkoutSection(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<SettingsCubit>();
    return SettingsSection(
      title: l10n.settingsWorkoutSection,
      children: [
        SegmentedSetting<WeightUnit>(
          icon: Icons.scale_outlined,
          label: l10n.settingsWeightUnit,
          value: settings.weightUnit,
          options: const [
            (value: WeightUnit.kg, label: 'kg'),
            (value: WeightUnit.lb, label: 'lb'),
          ],
          onChanged: cubit.setWeightUnit,
        ),
        SegmentedSetting<DistanceUnit>(
          icon: Icons.straighten_outlined,
          label: l10n.settingsDistanceUnit,
          value: settings.distanceUnit,
          options: const [
            (value: DistanceUnit.km, label: 'km'),
            (value: DistanceUnit.mi, label: 'mi'),
          ],
          onChanged: cubit.setDistanceUnit,
        ),
        SegmentedSetting<int>(
          icon: Icons.timer_outlined,
          label: l10n.settingsDefaultRestTimer,
          value: settings.defaultRestSeconds,
          options: const [
            (value: 60, label: '60 s'),
            (value: 90, label: '90 s'),
            (value: 120, label: '120 s'),
          ],
          onChanged: cubit.setDefaultRestSeconds,
        ),
        SwitchSetting(
          icon: Icons.notifications_active_outlined,
          label: l10n.settingsSoundVibration,
          value: settings.soundAndVibration,
          onChanged: cubit.setSoundAndVibration,
        ),
        SwitchSetting(
          icon: Icons.play_circle_outline,
          label: l10n.settingsAutoStart,
          value: settings.autoStartWorkout,
          onChanged: cubit.setAutoStartWorkout,
        ),
        SwitchSetting(
          icon: Icons.light_mode_outlined,
          label: l10n.settingsKeepScreenOn,
          value: settings.keepScreenOn,
          onChanged: cubit.setKeepScreenOn,
        ),
        SettingsTile(
          icon: Icons.calendar_today_outlined,
          label: l10n.settingsFirstDayOfWeek,
          trailing: _trailingValue(
            scheme,
            AppDateUtils.weekdayName(settings.firstDayOfWeek),
          ),
          onTap: () => SettingsDialogs.pickFirstDayOfWeek(
            context,
            settings.firstDayOfWeek,
          ),
        ),
      ],
    );
  }

  Widget _buildMyBodySection(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<SettingsCubit>();
    return SettingsSection(
      title: l10n.settingsMyBodySection,
      children: [
        SegmentedSetting<HeightUnit>(
          icon: Icons.height_outlined,
          label: l10n.settingsHeightUnit,
          value: settings.heightUnit,
          options: const [
            (value: HeightUnit.cm, label: 'cm'),
            (value: HeightUnit.inches, label: 'in'),
          ],
          onChanged: cubit.setHeightUnit,
        ),
        SegmentedSetting<BmiScale>(
          icon: Icons.monitor_weight_outlined,
          label: l10n.settingsBmiScale,
          value: settings.bmiScale,
          options: const [
            (value: BmiScale.who, label: 'WHO'),
            (value: BmiScale.asian, label: 'Asian'),
          ],
          onChanged: cubit.setBmiScale,
        ),
        SettingsTile(
          icon: Icons.flag_outlined,
          label: l10n.settingsBodyGoal,
          trailing: _trailingValue(scheme, settings.bodyGoal),
          onTap: () => SettingsDialogs.pickBodyGoal(context, settings.bodyGoal),
        ),
        SettingsTile(
          icon: Icons.tune_outlined,
          label: l10n.settingsMeasurementFields,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${settings.enabledMeasurementGroups.length} groups',
                style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_outlined,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          onTap: () => Navigator.of(context).push(
            AppPageRoute<void>(
              builder: (_) => const MeasurementFieldsPage(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthSection(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final repo = getIt.isRegistered<HealthRepository>()
        ? getIt<HealthRepository>()
        : null;
    final platformName = repo?.platform.label ?? 'Health Sync';

    if (repo == null) {
      return SettingsSection(
        title: 'Health service',
        children: [
          SettingsTile(
            icon: Icons.monitor_heart_outlined,
            label: 'Health Service',
            sublabel: 'Connect and manage $platformName',
            trailing: _trailingValue(scheme, 'Open'),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.health),
          ),
        ],
      );
    }

    return ValueListenableBuilder<bool>(
      valueListenable: repo.connectedNotifier,
      builder: (context, isConnected, _) {
        return SettingsSection(
          title: 'Health service',
          children: [
            SettingsTile(
              icon: Icons.monitor_heart_outlined,
              label: 'Health Service',
              sublabel: isConnected
                  ? '$platformName connected · Manage permissions & sync'
                  : 'Connect $platformName & manage permissions',
              trailing: _trailingValue(
                scheme,
                isConnected ? 'Connected' : 'Connect',
              ),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.health),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDataSection(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsSection(
      title: l10n.settingsDataSection,
      children: [
        SettingsTile(
          icon: Icons.backup_outlined,
          label: l10n.settingsDataManagement,
          sublabel: l10n.settingsDataManagementSub,
          trailing: Icon(
            Icons.chevron_right_outlined,
            color: scheme.onSurfaceVariant,
          ),
          onTap: () =>
              Navigator.of(context).pushNamed(AppRoutes.dataManagement),
        ),
        SettingsTile(
          icon: Icons.delete_forever_outlined,
          label: l10n.settingsResetAllData,
          isDestructive: true,
          onTap: () => SettingsDialogs.handleResetAllData(context),
        ),
      ],
    );
  }

  Widget _buildHelpSection(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<PackageInfo>(
      future: _packageInfoFuture,
      builder: (context, snap) {
        final version = (snap.data?.version.isNotEmpty ?? false)
            ? snap.data!.version
            : AppConstants.defaultAppVersion;
        return SettingsSection(
          title: l10n.settingsHelpSection,
          children: [
            SettingsTile(
              icon: Icons.menu_book_outlined,
              label: l10n.settingsHowToUse,
              trailing: Icon(
                Icons.chevron_right_outlined,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () => Navigator.of(context).push(
                AppPageRoute<void>(builder: (_) => const GuidePage()),
              ),
            ),
            SettingsTile(
              icon: Icons.slideshow_outlined,
              label: l10n.settingsReplayOnboarding,
              trailing: Icon(
                Icons.chevron_right_outlined,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () => Navigator.of(context).push(
                AppPageRoute<void>(
                  builder: (_) => const OnboardingScreen(isReplay: true),
                ),
              ),
            ),
            SettingsTile(
              icon: Icons.help_outline,
              label: l10n.settingsFaq,
              trailing: Icon(
                Icons.chevron_right_outlined,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () => Navigator.of(
                context,
              ).push(AppPageRoute<void>(builder: (_) => const FaqPage())),
            ),
            SettingsTile(
              icon: Icons.feedback_outlined,
              label: l10n.settingsSendFeedback,
              trailing: Icon(
                Icons.chevron_right_outlined,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () => SharePlus.instance.share(
                ShareParams(text: 'Gym Tracker v$version feedback:'),
              ),
            ),
            SettingsTile(
              icon: Icons.info_outline,
              label: l10n.settingsAppVersion,
              trailing: Text(
                version,
                style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
              ),
            ),
          ],
        );
      },
    );
  }
}
