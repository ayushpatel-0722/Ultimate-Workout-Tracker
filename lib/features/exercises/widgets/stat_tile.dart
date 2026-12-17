import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

/// Stat tile delegating to [AppStatTile].
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.showTrophy = false,
  });

  final String label;
  final String value;
  final bool showTrophy;

  @override
  Widget build(BuildContext context) {
    return AppStatTile(label: label, value: value, showTrophy: showTrophy);
  }
}
