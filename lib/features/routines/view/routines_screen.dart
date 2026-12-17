import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/empty_state.dart';

class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DrawerScreenScaffold(
      title: 'Manage Routines',
      currentRoute: AppRoutes.routines,
      body: EmptyState(
        icon: Icons.calendar_view_week_outlined,
        title: 'Manage Routines',
        subtitle: 'Weekly split and routine exercises will appear here.',
      ),
    );
  }
}
