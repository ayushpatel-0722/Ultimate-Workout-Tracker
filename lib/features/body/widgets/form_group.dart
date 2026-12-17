import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

class FormGroup extends StatefulWidget {
  const FormGroup({
    super.key,
    required this.title,
    this.initiallyExpanded = false,
    required this.children,
  });

  final String title;
  final bool initiallyExpanded;
  final List<Widget> children;

  @override
  State<FormGroup> createState() => _FormGroupState();
}

class _FormGroupState extends State<FormGroup> {
  late final ValueNotifier<bool> _expandedNotifier;

  @override
  void initState() {
    super.initState();
    _expandedNotifier = ValueNotifier<bool>(widget.initiallyExpanded);
  }

  @override
  void dispose() {
    _expandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ValueListenableBuilder<bool>(
      valueListenable: _expandedNotifier,
      builder: (context, expanded, _) {
        return AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(
                  sc.radius(AppSpacing.cardRadius),
                ),
                onTap: () => _expandedNotifier.value = !expanded,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: sc.setHeight(AppSpacing.largeButtonHeight),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: sc.setWidth(AppSpacing.lg),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up_outlined
                              : Icons.keyboard_arrow_down_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                crossFadeState: expanded
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: Padding(
                  padding: EdgeInsets.fromLTRB(
                    sc.setWidth(AppSpacing.lg),
                    0,
                    sc.setWidth(AppSpacing.lg),
                    sc.setHeight(AppSpacing.lg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(height: 1),
                      AppSizedBox.h12,
                      ...widget.children,
                    ],
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}
