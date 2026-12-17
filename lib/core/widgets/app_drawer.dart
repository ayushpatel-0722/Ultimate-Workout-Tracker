import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';

class _DrawerItem {
  const _DrawerItem({
    required this.route,
    required this.label,
    required this.icon,
  });

  final String route;
  final String label;
  final IconData icon;
}

/// Primary navigation drawer (no bottom navigation bar).
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.currentRoute});

  final String currentRoute;

  static const List<_DrawerItem> _items = [
    _DrawerItem(
      route: AppRoutes.home,
      label: 'Home',
      icon: Icons.home_outlined,
    ),
    _DrawerItem(
      route: AppRoutes.routines,
      label: 'Manage Routines',
      icon: Icons.calendar_view_week_outlined,
    ),
    _DrawerItem(
      route: AppRoutes.categories,
      label: 'Categories',
      icon: Icons.category_outlined,
    ),
    _DrawerItem(
      route: AppRoutes.exercises,
      label: 'All Exercises',
      icon: Icons.fitness_center_outlined,
    ),
    _DrawerItem(
      route: AppRoutes.history,
      label: 'History',
      icon: Icons.history_outlined,
    ),
    _DrawerItem(
      route: AppRoutes.myBody,
      label: 'My Body',
      icon: Icons.monitor_weight_outlined,
    ),
    _DrawerItem(
      route: AppRoutes.settings,
      label: 'Settings',
      icon: Icons.settings_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimens.space16),
              child: Row(
                children: [
                  Icon(
                    Icons.fitness_center_outlined,
                    color: scheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: AppDimens.space12),
                  Text('Gym Tracker', style: theme.textTheme.headlineSmall),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.space8,
                  vertical: AppDimens.space8,
                ),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final isSelected = item.route == currentRoute;
                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: scheme.secondaryContainer,
                    selectedColor: scheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                    ),
                    minTileHeight: AppDimens.minTapTarget,
                    leading: Icon(
                      item.icon,
                      color: isSelected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    title: Text(
                      item.label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: isSelected ? scheme.primary : scheme.onSurface,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      if (!isSelected) {
                        Navigator.of(context).pushReplacementNamed(item.route);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scaffold wrapper for top-level drawer screens; back navigates to Home.
class DrawerScreenScaffold extends StatelessWidget {
  const DrawerScreenScaffold({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final String currentRoute;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final isHome = currentRoute == AppRoutes.home;

    return PopScope(
      canPop: isHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !isHome) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        drawer: AppDrawer(currentRoute: currentRoute),
        body: Padding(
          padding: const EdgeInsets.all(AppDimens.pageMargin),
          child: body,
        ),
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
