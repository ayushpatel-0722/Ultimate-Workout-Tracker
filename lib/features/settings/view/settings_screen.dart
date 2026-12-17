import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/widgets/app_card.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/features/onboarding/view/onboarding_screen.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeTheme = context.watch<ThemeCubit>().state;

    return DrawerScreenScaffold(
      title: 'Settings',
      currentRoute: AppRoutes.settings,
      body: ListView(
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: Text('Hariyali Theme', style: theme.textTheme.titleMedium),
              subtitle: Text(
                activeTheme == AppThemeType.hariyali
                    ? 'Forest green theme active'
                    : 'Dark Gym theme active',
                style: theme.textTheme.bodyMedium,
              ),
              value: activeTheme == AppThemeType.hariyali,
              onChanged: (enabled) {
                context.read<ThemeCubit>().setTheme(
                      enabled ? AppThemeType.hariyali : AppThemeType.darkGym,
                    );
              },
            ),
          ),
          const SizedBox(height: AppDimens.space12),
          AppCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.dataManagement),
            child: ListTile(
              leading: const Icon(Icons.storage_outlined),
              title: Text('Data Management', style: theme.textTheme.titleMedium),
              subtitle: Text(
                'Export, import, backup & restore',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right_outlined),
            ),
          ),
          const SizedBox(height: AppDimens.space12),
          AppCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const OnboardingScreen(isReplay: true),
              ),
            ),
            child: ListTile(
              leading: const Icon(Icons.slideshow_outlined),
              title: Text('Replay onboarding', style: theme.textTheme.titleMedium),
              subtitle: Text(
                'View the 4-step app walkthrough again',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
