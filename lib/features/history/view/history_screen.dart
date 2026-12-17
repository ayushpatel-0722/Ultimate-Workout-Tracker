import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/empty_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DrawerScreenScaffold(
      title: 'History',
      currentRoute: AppRoutes.history,
      body: EmptyState(
        icon: Icons.history_outlined,
        title: 'Workout History',
        subtitle: 'Calendar, past workouts, and progress charts will appear here.',
      ),
    );
  }
}
