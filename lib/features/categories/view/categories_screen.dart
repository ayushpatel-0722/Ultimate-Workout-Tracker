import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/empty_state.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DrawerScreenScaffold(
      title: 'Categories',
      currentRoute: AppRoutes.categories,
      body: EmptyState(
        icon: Icons.category_outlined,
        title: 'Categories',
        subtitle: 'Muscle group categories will appear here.',
      ),
    );
  }
}
