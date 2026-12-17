import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

/// Month section header delegating to [AppSectionHeader].
class MonthSectionHeader extends StatelessWidget {
  const MonthSectionHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return AppSectionHeader(title: label);
  }
}
