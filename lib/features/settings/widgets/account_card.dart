import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/account_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_tile.dart';

/// Account section card for Guest or Signed-in state.
class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.account,
    required this.onSignInGoogle,
    required this.onSignInEmail,
    required this.onLogout,
    required this.onDeleteAccount,
  });

  final AccountState account;
  final VoidCallback onSignInGoogle;
  final VoidCallback onSignInEmail;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
      ),
      child: !account.isSignedIn
          ? Padding(
              padding: const EdgeInsets.all(AppDimens.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.person_outline,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppDimens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Guest',
                                  style: AppTextStyles.title(scheme.onSurface),
                                ),
                                const SizedBox(width: AppDimens.space8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimens.space8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(
                                      AppDimens.radiusPill,
                                    ),
                                    border: Border.all(
                                      color: scheme.outlineVariant,
                                      width: AppDimens.borderWidth,
                                    ),
                                  ),
                                  child: Text(
                                    'Offline',
                                    style: AppTextStyles.label(
                                      scheme.onSurfaceVariant,
                                    ).copyWith(fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sign in to show your name. Data stays on this phone.',
                              style: AppTextStyles.smallBody(
                                scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.space16),
                  SizedBox(
                    width: double.infinity,
                    height: AppDimens.minTapTarget,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.login_outlined, size: 18),
                      onPressed: onSignInGoogle,
                      label: const Text('Sign in with Google'),
                    ),
                  ),
                  const SizedBox(height: AppDimens.space4),
                  Center(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: onSignInEmail,
                      child: const Text('Sign in with email'),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppDimens.space16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          account.initials,
                          style: AppTextStyles.title(
                            scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              account.name,
                              style: AppTextStyles.title(scheme.onSurface),
                            ),
                            if (account.email != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                account.email!,
                                style: AppTextStyles.smallBody(
                                  scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
                SettingsTile(
                  icon: Icons.logout_outlined,
                  label: 'Logout',
                  onTap: onLogout,
                ),
                Divider(
                  height: 1,
                  indent: AppDimens.space16 + 36 + AppDimens.space12,
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
                SettingsTile(
                  icon: Icons.delete_outline,
                  label: 'Delete account',
                  isDestructive: true,
                  onTap: onDeleteAccount,
                ),
              ],
            ),
    );
  }
}
