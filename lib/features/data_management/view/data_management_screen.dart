import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/widgets/empty_state.dart';

class DataManagementScreen extends StatelessWidget {
  const DataManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Management')),
      body: const Padding(
        padding: EdgeInsets.all(AppDimens.pageMargin),
        child: EmptyState(
          icon: Icons.storage_outlined,
          title: 'Data Management',
          subtitle: 'CSV export/import and database backup/restore will appear here.',
        ),
      ),
    );
  }
}
