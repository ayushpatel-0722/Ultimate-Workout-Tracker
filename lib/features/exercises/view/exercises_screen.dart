import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/empty_state.dart';

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DrawerScreenScaffold(
      title: 'All Exercises',
      currentRoute: AppRoutes.exercises,
      body: EmptyState(
        icon: Icons.fitness_center_outlined,
        title: 'All Exercises',
        subtitle: 'Exercise library and custom exercises will appear here.',
      ),
    );
  }
}
