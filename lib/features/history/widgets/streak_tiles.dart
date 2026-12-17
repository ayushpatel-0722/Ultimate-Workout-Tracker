import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

/// Two side-by-side streak tiles: Current streak and Longest streak.
class StreakTiles extends StatelessWidget {
  const StreakTiles({super.key, required this.streak});

  final StreakInfo streak;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppStatTile(
            label: 'Current streak',
            value:
                '🔥 ${streak.currentStreak} ${streak.currentStreak == 1 ? 'day' : 'days'}',
          ),
        ),
        AppSizedBox.w8,
        Expanded(
          child: AppStatTile(
            label: 'Longest',
            value:
                '🏆 ${streak.longestStreak} ${streak.longestStreak == 1 ? 'day' : 'days'}',
          ),
        ),
      ],
    );
  }
}
