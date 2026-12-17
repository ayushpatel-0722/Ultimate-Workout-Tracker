import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/empty_state.dart';

class MyBodyScreen extends StatelessWidget {
  const MyBodyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DrawerScreenScaffold(
      title: 'My Body',
      currentRoute: AppRoutes.myBody,
      body: EmptyState(
        icon: Icons.monitor_weight_outlined,
        title: 'My Body',
        subtitle: 'Body weight and measurement tracking will appear here.',
      ),
    );
  }
}
