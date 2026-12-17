import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_event.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Full-width pill segmented toggle: "List" | "Calendar".
class HistoryViewToggle extends StatelessWidget {
  const HistoryViewToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final HistoryViewMode mode;
  final ValueChanged<HistoryViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSegmentedToggle(
      labels: [l10n.historyListTab, l10n.historyCalendarTab],
      selectedIndex: mode == HistoryViewMode.list ? 0 : 1,
      onChanged: (index) => onChanged(
        index == 0 ? HistoryViewMode.list : HistoryViewMode.calendar,
      ),
    );
  }
}
