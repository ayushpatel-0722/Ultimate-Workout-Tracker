import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Displays "Monday — Chest & Triceps" (or just "Monday" if no custom subtitle)
/// with a pencil edit button and "6 exercises · 3 categories" summary below.
class DayTitleRow extends StatelessWidget {
  const DayTitleRow({
    super.key,
    required this.weekday,
    required this.subtitle,
    required this.exerciseCount,
    required this.categoryCount,
    required this.onRename,
  });

  final int weekday;
  final String subtitle;
  final int exerciseCount;
  final int categoryCount;
  final ValueChanged<String> onRename;

  String get _weekdayName => AppDateUtils.weekdayName(weekday);

  bool get _hasCustomSubtitle =>
      subtitle.trim().isNotEmpty &&
      subtitle.trim().toLowerCase() != _weekdayName.toLowerCase();

  String get _displayTitle =>
      _hasCustomSubtitle ? '$_weekdayName — ${subtitle.trim()}' : _weekdayName;

  Future<void> _showRenameDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: _hasCustomSubtitle ? subtitle.trim() : '',
    );
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Rename $_weekdayName'),
          content: TextField(
            controller: controller,
            maxLength: AppConstants.maxRoutineSubtitleLength,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'e.g. Chest & Triceps (optional)',
            ),
          ),
          actions: [
            AppButtonText(
              label: l10n.commonCancel,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            AppButtonPrimary(
              label: l10n.commonDone,
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result != null) {
      onRename(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final exLabel = exerciseCount == 1 ? 'exercise' : 'exercises';
    final catLabel = categoryCount == 1 ? 'category' : 'categories';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            AppIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'Rename day',
              onPressed: () => _showRenameDialog(context),
            ),
          ],
        ),
        Text(
          '$exerciseCount $exLabel · $categoryCount $catLabel',
          style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
