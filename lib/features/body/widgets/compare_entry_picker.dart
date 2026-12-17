import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';

class CompareEntryPicker extends StatelessWidget {
  const CompareEntryPicker({
    super.key,
    required this.entryA,
    required this.entryB,
    required this.days,
    required this.allEntries,
    required this.weightUnit,
    required this.onPickA,
    required this.onPickB,
    required this.onSwap,
  });

  final BodyMeasurement entryA;
  final BodyMeasurement entryB;
  final int days;
  final List<BodyMeasurement> allEntries;
  final WeightUnit weightUnit;
  final ValueChanged<String> onPickA;
  final ValueChanged<String> onPickB;
  final VoidCallback onSwap;

  Future<void> _openEntryPicker(
    BuildContext context, {
    required String title,
    required String currentId,
    required ValueChanged<String> onPicked,
  }) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppDimens.space12),
              Padding(
                padding: const EdgeInsets.all(AppDimens.space16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: AppTextStyles.title(scheme.onSurface),
                  ),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: allEntries.length,
                  itemBuilder: (_, i) {
                    final e = allEntries[i];
                    return ListTile(
                      title: Text(AppDateUtils.formatFullDate(e.parsedDate)),
                      subtitle: Text(
                        UnitConverter.formatWeight(e.weightKg, weightUnit),
                        style: AppTextStyles.numberSmall(
                          scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: e.id == currentId
                          ? Icon(Icons.check, color: scheme.primary)
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(e.id),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    if (chosen != null) onPicked(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _DatePillButton(
                prefix: 'A',
                date: entryA.parsedDate,
                onTap: () => _openEntryPicker(
                  context,
                  title: 'Select entry A',
                  currentId: entryA.id,
                  onPicked: onPickA,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.space8),
              child: IconButton(
                tooltip: 'Swap A and B',
                onPressed: onSwap,
                style: IconButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                ),
                icon: const Icon(Icons.swap_horiz_outlined),
              ),
            ),
            Expanded(
              child: _DatePillButton(
                prefix: 'B',
                date: entryB.parsedDate,
                onTap: () => _openEntryPicker(
                  context,
                  title: 'Select entry B',
                  currentId: entryB.id,
                  onPicked: onPickB,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.space4),
        Text(
          '${days.abs()} days',
          style: AppTextStyles.numberSmall(scheme.onSurfaceVariant)
              .copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

class _DatePillButton extends StatelessWidget {
  const _DatePillButton({
    required this.prefix,
    required this.date,
    required this.onTap,
  });

  final String prefix;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        onTap: onTap,
        child: Container(
          height: AppDimens.minTapTarget,
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.space12),
          alignment: Alignment.center,
          child: Text(
            '$prefix: ${AppDateUtils.formatFullDate(date)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.numberSmall(scheme.onSecondaryContainer)
                .copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
