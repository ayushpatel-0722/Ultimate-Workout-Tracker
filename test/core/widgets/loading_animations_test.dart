import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

void main() {
  Widget wrapTheme(ThemeData theme, Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        disableAnimations: disableAnimations,
      ),
      child: MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) {
            SizeConfig.instance.init(context);
            return Scaffold(body: child);
          },
        ),
      ),
    );
  }

  testWidgets('AppScreenSkeleton renders every layout across Dark, Hariyali, and Light themes', (
    tester,
  ) async {
    for (final theme in [
      AppTheme.fromType(AppThemeType.darkGym),
      AppTheme.fromType(AppThemeType.hariyali),
      AppTheme.light(),
    ]) {
      for (final layout in AppSkeletonLayout.values) {
        await tester.pumpWidget(
          wrapTheme(theme, AppScreenSkeleton(layout: layout)),
        );
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.byType(AppShimmer), findsOneWidget);
      }
    }
  });

  testWidgets('AppStateSwitcher transitions cleanly from skeleton to loaded data', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapTheme(
        AppTheme.fromType(AppThemeType.darkGym),
        const AppStateSwitcher(
          child: KeyedSubtree(
            key: ValueKey('loading'),
            child: AppScreenSkeleton(layout: AppSkeletonLayout.home),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(AppScreenSkeleton), findsOneWidget);

    await tester.pumpWidget(
      wrapTheme(
        AppTheme.fromType(AppThemeType.darkGym),
        const AppStateSwitcher(
          child: KeyedSubtree(
            key: ValueKey('loaded'),
            child: Text('Loaded Workout'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Loaded Workout'), findsOneWidget);
    expect(find.byType(AppScreenSkeleton), findsNothing);
  });

  testWidgets('AppStaggeredReveal animates once and disposes cleanly when cancelled early', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapTheme(
        AppTheme.fromType(AppThemeType.darkGym),
        const Column(
          children: [
            AppStaggeredReveal(index: 0, child: Text('Card 0')),
            AppStaggeredReveal(index: 3, child: Text('Card 3')),
          ],
        ),
      ),
    );

    // Unmount immediately before the staggered delay timer fires.
    await tester.pumpWidget(
      wrapTheme(AppTheme.fromType(AppThemeType.darkGym), const SizedBox()),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('AppStaggeredReveal and AppStateSwitcher honor disableAnimations', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapTheme(
        AppTheme.fromType(AppThemeType.darkGym),
        const AppStateSwitcher(
          child: KeyedSubtree(
            key: ValueKey('instant'),
            child: AppStaggeredReveal(index: 4, child: Text('Instant Data')),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.text('Instant Data'), findsOneWidget);
  });

  testWidgets('AppPageRoute uses 1-second duration and settles cleanly', (
    tester,
  ) async {
    final route = AppPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Destination')),
    );
    expect(route.transitionDuration, const Duration(seconds: 1));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromType(AppThemeType.darkGym),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(route),
              child: const Text('Go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Destination'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Destination'), findsOneWidget);
  });
}
