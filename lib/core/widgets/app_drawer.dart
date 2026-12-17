import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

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
  const AppDrawer({
    super.key,
    required this.currentRoute,
    this.profileName,
    this.streakDays,
  });

  final String currentRoute;
  final String? profileName;
  final int? streakDays;

  String _resolveProfileName(AppLocalizations l10n) {
    if (profileName != null && profileName!.trim().isNotEmpty) {
      return profileName!.trim();
    }
    if (getIt.isRegistered<SharedPreferences>()) {
      final stored = getIt<SharedPreferences>().getString(
        AppConstants.prefProfileName,
      );
      if (stored != null && stored.trim().isNotEmpty) return stored.trim();
    }
    return l10n.drawerGuest;
  }

  int _resolveStreakDays() {
    if (streakDays != null) return streakDays!;
    if (getIt.isRegistered<SharedPreferences>()) {
      return getIt<SharedPreferences>().getInt(AppConstants.prefStreakDays) ??
          0;
    }
    return 0;
  }

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final l10n = AppLocalizations.of(context);

    return Drawer(
      width: sc.setWidth(AppSpacing.drawerWidth),
      backgroundColor: scheme.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(sc.radius(AppSpacing.drawerRadius)),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, l10n),
            const Divider(),
            Expanded(child: _buildMenu(context, l10n)),
            const Divider(),
            _buildFooter(context, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final name = _resolveProfileName(l10n);
    final streak = _resolveStreakDays();

    return Padding(
      padding: EdgeInsets.all(sc.setWidth(AppSpacing.xl)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: sc.setWidth(48),
                height: sc.setWidth(48),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _initialsFor(name),
                  style: AppTextStyles.title(scheme.onSecondaryContainer),
                ),
              ),
              AppSizedBox.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title(scheme.onSurface),
                    ),
                    AppSizedBox.h2,
                    Text(
                      l10n.drawerOfflineProfile,
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSizedBox.h16,
          AppChip(label: '🔥 $streak-day streak', useSecondaryContainer: true),
        ],
      ),
    );
  }

  Widget _buildMenu(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final items = [
      _DrawerItem(
        route: AppRoutes.home,
        label: l10n.drawerHome,
        icon: Icons.home_outlined,
      ),
      _DrawerItem(
        route: AppRoutes.routines,
        label: l10n.drawerManageRoutines,
        icon: Icons.calendar_month_outlined,
      ),
      _DrawerItem(
        route: AppRoutes.categories,
        label: l10n.drawerCategories,
        icon: Icons.category_outlined,
      ),
      _DrawerItem(
        route: AppRoutes.exercises,
        label: l10n.drawerAllExercises,
        icon: Icons.fitness_center_outlined,
      ),
      _DrawerItem(
        route: AppRoutes.history,
        label: l10n.drawerHistory,
        icon: Icons.history_outlined,
      ),
      _DrawerItem(
        route: AppRoutes.myBody,
        label: l10n.drawerMyBody,
        icon: Icons.monitor_weight_outlined,
      ),
      _DrawerItem(
        route: AppRoutes.health,
        label: l10n.drawerHealthService,
        icon: Icons.monitor_heart_outlined,
      ),
      _DrawerItem(
        route: AppRoutes.settings,
        label: l10n.drawerSettings,
        icon: Icons.settings_outlined,
      ),
    ];

    return ListView.separated(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.md),
        vertical: sc.setHeight(AppSpacing.md),
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) => AppSizedBox.h4,
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = item.route == currentRoute;
        final fg = isSelected ? scheme.onSecondaryContainer : scheme.onSurface;
        final iconFg = isSelected
            ? scheme.onSecondaryContainer
            : scheme.onSurfaceVariant;
        final pillRadius = BorderRadius.circular(
          sc.radius(AppSpacing.pillRadius),
        );

        return Material(
          color: isSelected
              ? scheme.secondaryContainer
              : scheme.surface.withValues(alpha: 0),
          borderRadius: pillRadius,
          child: InkWell(
            borderRadius: pillRadius,
            onTap: () {
              final navigator = Navigator.of(context);
              Scaffold.maybeOf(context)?.closeDrawer();
              if (!isSelected) {
                navigator.pushReplacementNamed(
                  item.route,
                  arguments: kDrawerReplaceRouteArg,
                );
              }
            },
            child: Container(
              height: sc.setHeight(56),
              padding: EdgeInsets.symmetric(
                horizontal: sc.setWidth(AppSpacing.lg),
              ),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    size: sc.setWidth(AppSpacing.iconSize),
                    color: iconFg,
                  ),
                  AppSizedBox.w16,
                  Expanded(
                    child: Text(
                      item.label,
                      style: AppTextStyles.body(fg)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooter(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.xl),
        vertical: sc.setHeight(AppSpacing.lg),
      ),
      child: Text(
        l10n.drawerVersionFooter,
        style: AppTextStyles.label(scheme.onSurfaceVariant).copyWith(
          fontWeight: FontWeight.w500,
          fontFeatures: const [FontFeature.tabularFigures()],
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
    final sc = SizeConfig.instance;

    return PopScope(
      canPop: isHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !isHome) {
          Navigator.of(context).pushReplacementNamed(
            AppRoutes.home,
            arguments: kDrawerReplaceRouteArg,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        drawer: AppDrawer(currentRoute: currentRoute),
        body: Padding(
          padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
          child: body,
        ),
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
