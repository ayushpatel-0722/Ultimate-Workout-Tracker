import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_state.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';

/// Displays native health platform status, last sync timestamp, and actions.
class HealthConnectionCard extends StatelessWidget {
  const HealthConnectionCard({
    super.key,
    required this.state,
    required this.onConnect,
    required this.onSyncNow,
    required this.onManagePermissions,
    required this.onDisconnect,
    required this.onInstallHealthConnect,
  });

  final HealthState state;
  final VoidCallback onConnect;
  final VoidCallback onSyncNow;
  final VoidCallback onManagePermissions;
  final VoidCallback onDisconnect;
  final VoidCallback onInstallHealthConnect;

  static final DateFormat _syncFormat = DateFormat('d MMM yyyy · h:mm a');

  IconData _platformIcon(NativeHealthPlatform platform) {
    return switch (platform) {
      NativeHealthPlatform.appleHealth => Icons.favorite_outline,
      NativeHealthPlatform.healthConnect => Icons.monitor_heart_outlined,
      NativeHealthPlatform.unsupported => Icons.health_and_safety_outlined,
    };
  }

  ({String label, Color bg, Color fg}) _statusBadge(
    ColorScheme scheme,
    AppColorsExtension appColors,
  ) {
    return switch (state.phase) {
      HealthSyncPhase.dataLoaded => (
        label: 'Connected',
        bg: appColors.successContainer,
        fg: appColors.success,
      ),
      HealthSyncPhase.empty => (
        label: 'Connected · No data',
        bg: appColors.successContainer,
        fg: appColors.success,
      ),
      HealthSyncPhase.partiallyAuthorized => (
        label: 'Partial access',
        bg: scheme.secondaryContainer,
        fg: scheme.onSecondaryContainer,
      ),
      HealthSyncPhase.fetchingData || HealthSyncPhase.requestingPermissions => (
        label: 'Syncing...',
        bg: scheme.secondaryContainer,
        fg: scheme.onSecondaryContainer,
      ),
      HealthSyncPhase.healthConnectInstallRequired => (
        label: 'Install required',
        bg: scheme.secondaryContainer,
        fg: scheme.onSecondaryContainer,
      ),
      HealthSyncPhase.permissionDenied => (
        label: 'Permission needed',
        bg: scheme.errorContainer.withValues(alpha: 0.35),
        fg: scheme.error,
      ),
      HealthSyncPhase.platformUnavailable => (
        label: 'Unavailable',
        bg: scheme.surfaceContainerHigh,
        fg: scheme.onSurfaceVariant,
      ),
      HealthSyncPhase.error => (
        label: 'Sync issue',
        bg: scheme.errorContainer.withValues(alpha: 0.35),
        fg: scheme.error,
      ),
      HealthSyncPhase.notConnected ||
      HealthSyncPhase.checkingAvailability ||
      HealthSyncPhase.initial => (
        label: 'Not connected',
        bg: scheme.surfaceContainerHigh,
        fg: scheme.onSurfaceVariant,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final badge = _statusBadge(scheme, appColors);
    final lastSync = state.lastSyncedAt;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: sc.setWidth(44),
                height: sc.setWidth(44),
                decoration: BoxDecoration(
                  color: state.isConnected
                      ? scheme.secondaryContainer
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(sc.radius(12)),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _platformIcon(state.platform),
                  color: state.isConnected
                      ? scheme.onSecondaryContainer
                      : scheme.primary,
                ),
              ),
              AppSizedBox.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.isConnected
                          ? '${state.platform.label} Connected'
                          : 'Connect ${state.platform.label}',
                      style: AppTextStyles.title(scheme.onSurface),
                    ),
                    AppSizedBox.h2,
                    Text(
                      state.platform.shortLabel,
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: sc.setWidth(AppSpacing.sm),
                  vertical: sc.setHeight(AppSpacing.xs),
                ),
                decoration: BoxDecoration(
                  color: badge.bg,
                  borderRadius: BorderRadius.circular(
                    sc.radius(AppSpacing.pillRadius),
                  ),
                ),
                child: Text(
                  badge.label,
                  style: AppTextStyles.label(badge.fg).copyWith(
                    fontSize: sc.setSp(11),
                  ),
                ),
              ),
            ],
          ),
          AppSizedBox.h12,
          Text(
            _descriptionText(),
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
          if (state.isConnected && lastSync != null) ...[
            AppSizedBox.h8,
            Row(
              children: [
                Icon(
                  Icons.sync_outlined,
                  size: sc.setWidth(14),
                  color: scheme.onSurfaceVariant,
                ),
                AppSizedBox.w4,
                Expanded(
                  child: Text(
                    state.snapshot?.isFromCache == true
                        ? 'Cached · Last synced ${_syncFormat.format(lastSync)}'
                        : 'Last synced ${_syncFormat.format(lastSync)}',
                    style: AppTextStyles.numberSmall(scheme.onSurfaceVariant)
                        .copyWith(fontSize: sc.setSp(12)),
                  ),
                ),
              ],
            ),
          ],
          if (state.phase == HealthSyncPhase.partiallyAuthorized &&
              state.permissionReport != null) ...[
            AppSizedBox.h8,
            Text(
              'Missing access for: ${state.permissionReport!.deniedCategories.map((c) => c.label).join(', ')}',
              style: AppTextStyles.smallBody(scheme.primary),
            ),
          ],
          AppSizedBox.h16,
          _buildActionButtons(context),
        ],
      ),
    );
  }

  String _descriptionText() {
    return switch (state.phase) {
      HealthSyncPhase.healthConnectInstallRequired =>
        'Google Health Connect needs to be installed or updated on this device before syncing health data.',
      HealthSyncPhase.platformUnavailable =>
        'Health integration requires Android 9+ with Health Connect or an iPhone with Apple HealthKit.',
      HealthSyncPhase.permissionDenied =>
        'Read permission was not granted. Open settings or request access again to sync steps, heart rate, sleep, and body stats.',
      HealthSyncPhase.dataLoaded ||
      HealthSyncPhase.empty ||
      HealthSyncPhase.partiallyAuthorized ||
      HealthSyncPhase.fetchingData =>
        'Read-only sync keeps your health data strictly on this phone. Disconnecting stops reads without deleting any records in ${state.platform.label}.',
      _ =>
        'Allow read-only access to view your recorded activity, heart rate, sleep, body metrics, and workouts inside Gym Tracker.',
    };
  }

  Widget _buildActionButtons(BuildContext context) {
    if (state.phase == HealthSyncPhase.platformUnavailable) {
      return const SizedBox.shrink();
    }

    if (state.phase == HealthSyncPhase.healthConnectInstallRequired) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButtonPrimary(
            label: 'Install / Update Health Connect',
            icon: Icons.download_outlined,
            onPressed: onInstallHealthConnect,
          ),
          AppSizedBox.h8,
          AppButtonOutlined(
            label: 'Open Health Connect Settings',
            icon: Icons.settings_outlined,
            onPressed: onManagePermissions,
          ),
        ],
      );
    }

    if (!state.isConnected) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButtonPrimary(
            label: state.phase == HealthSyncPhase.permissionDenied
                ? 'Request Permissions Again'
                : 'Connect Health',
            icon: Icons.link_outlined,
            isLoading: state.phase == HealthSyncPhase.requestingPermissions,
            onPressed: state.phase == HealthSyncPhase.requestingPermissions
                ? null
                : onConnect,
          ),
          if (state.phase == HealthSyncPhase.permissionDenied) ...[
            AppSizedBox.h8,
            AppButtonOutlined(
              label: 'Open ${state.platform.label} Settings',
              icon: Icons.settings_outlined,
              onPressed: onManagePermissions,
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButtonPrimary(
          label: 'Sync Now',
          icon: Icons.sync_outlined,
          isLoading: state.isSyncing,
          onPressed: state.isSyncing ? null : onSyncNow,
        ),
        AppSizedBox.h8,
        AppButtonOutlined(
          label: 'Manage Permissions',
          icon: Icons.tune_outlined,
          expand: true,
          onPressed: onManagePermissions,
        ),
        AppSizedBox.h8,
        SizedBox(
          height: SizeConfig.instance.minTapTarget,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              side: BorderSide(
                color: Theme.of(context)
                    .colorScheme
                    .error
                    .withValues(alpha: 0.55),
                width: AppSpacing.borderWidth,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  SizeConfig.instance.radius(AppSpacing.buttonRadius),
                ),
              ),
            ),
            icon: Icon(
              Icons.link_off_outlined,
              size: SizeConfig.instance.setWidth(AppSpacing.smallIconSize),
            ),
            label: Text(
              'Disconnect ${state.platform.label}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onPressed: onDisconnect,
          ),
        ),
      ],
    );
  }
}
