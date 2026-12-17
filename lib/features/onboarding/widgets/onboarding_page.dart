import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/responsive/breakpoints.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

/// Single slide layout: rounded illustration panel, title, and body line.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.title,
    required this.body,
    required this.illustration,
  });

  final String title;
  final String body;
  final Widget illustration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isCompact = Breakpoints.isCompact(context);
    final panelPadding = isCompact ? AppDimens.space16 : AppDimens.space24;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.pageMargin),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(panelPadding),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: scheme.outlineVariant,
                      width: AppDimens.borderWidth,
                    ),
                  ),
                  child: illustration,
                ),
                const SizedBox(height: AppDimens.space24),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTextStyles.displayFont,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.18,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppDimens.space8),
                Text(
                  body,
                  style: AppTextStyles.body(scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
