import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/settings_section.dart';
import 'package:ultimateworkouttracker/features/settings/widgets/switch_setting.dart';

class MeasurementFieldsPage extends StatelessWidget {
  const MeasurementFieldsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Measurement fields')),
      body: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppDimens.pageMargin,
              AppDimens.pageMargin,
              AppDimens.pageMargin,
              AppDimens.pageMargin * 2 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Text(
                'Weight and height are always enabled.',
                style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
              ),
              SettingsSection(
                title: 'Optional groups',
                children: [
                  for (final group in MeasurementGroups.all)
                    SwitchSetting(
                      icon: Icons.straighten_outlined,
                      label: group.label,
                      sublabel: group.subtitle,
                      value: settings.enabledMeasurementGroups.contains(
                        group.id,
                      ),
                      onChanged: (val) =>
                          cubit.toggleMeasurementGroup(group.id, val),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
