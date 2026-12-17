import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/account_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/account_card.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/segmented_setting.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_dialogs.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_section.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_sections_body.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sc = SizeConfig.instance;
    final activeTheme = context.watch<ThemeCubit>().state;
    final account = context.watch<AccountCubit>().state;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }
      },
      child: Scaffold(
        drawer: const AppDrawer(currentRoute: AppRoutes.settings),
        appBar: AppBar(title: Text(l10n.settingsTitle)),
        body: BlocBuilder<SettingsCubit, AppSettings>(
          builder: (context, settings) {
            final horizontal = sc.setWidth(AppSpacing.pageMargin);
            final bottomInset = MediaQuery.paddingOf(context).bottom;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                sc.setHeight(AppSpacing.pageMargin),
                horizontal,
                sc.setHeight(AppSpacing.xxl) + bottomInset,
              ),
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: sc.setWidth(AppSpacing.xs),
                    bottom: sc.setHeight(AppSpacing.sm),
                  ),
                  child: Text(
                    l10n.settingsAccountSection.toUpperCase(),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 11,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                AppStaggeredReveal(
                  index: 0,
                  child: AccountCard(
                    account: account,
                    onSignInGoogle: () =>
                        SettingsDialogs.showSignInDialog(context),
                    onSignInEmail: () =>
                        SettingsDialogs.showSignInDialog(context),
                    onLogout: () => context.read<AccountCubit>().logout(),
                    onDeleteAccount: () =>
                        SettingsDialogs.handleDeleteAccount(context),
                  ),
                ),
                AppStaggeredReveal(
                  index: 1,
                  child: SettingsSection(
                    title: l10n.settingsAppearanceSection,
                    children: [
                      SegmentedSetting<AppThemeType>(
                        icon: Icons.palette_outlined,
                        label: l10n.settingsTheme,
                        value: activeTheme,
                        options: [
                          (
                            value: AppThemeType.darkGym,
                            label: l10n.settingsThemeDark,
                          ),
                          (
                            value: AppThemeType.hariyali,
                            label: l10n.settingsThemeHariyali,
                          ),
                        ],
                        onChanged: context.read<ThemeCubit>().setTheme,
                      ),
                    ],
                  ),
                ),
                AppStaggeredReveal(
                  index: 2,
                  child: SettingsSectionsBody(settings: settings),
                ),
                AppSizedBox.h24,
              ],
            );
          },
        ),
      ),
    );
  }
}
