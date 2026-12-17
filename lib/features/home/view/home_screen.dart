import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DrawerScreenScaffold(
      title: 'Today',
      currentRoute: AppRoutes.home,
      body: EmptyState(
        icon: Icons.fitness_center_outlined,
        title: 'Home Workout Logger',
        subtitle: 'Today’s routine and set logging will appear here.',
      ),
    );
  }
}
