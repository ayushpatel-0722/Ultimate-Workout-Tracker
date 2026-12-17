import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:ultimateworkouttracker/features/onboarding/widgets/illustrations/slide_1_last_time_illustration.dart';
import 'package:ultimateworkouttracker/features/onboarding/widgets/illustrations/slide_2_routine_illustration.dart';
import 'package:ultimateworkouttracker/features/onboarding/widgets/illustrations/slide_3_log_set_illustration.dart';
import 'package:ultimateworkouttracker/features/onboarding/widgets/illustrations/slide_4_progress_chart_illustration.dart';
import 'package:ultimateworkouttracker/features/onboarding/widgets/onboarding_page.dart';
import 'package:ultimateworkouttracker/features/onboarding/widgets/page_dots.dart';

/// 4-slide onboarding flow with Skip, swipe navigation, and Settings replay.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (_) => OnboardingCubit(getIt<SharedPreferences>()),
      child: _OnboardingView(isReplay: isReplay),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView({required this.isReplay});

  final bool isReplay;

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onSkip() async {
    final cubit = context.read<OnboardingCubit>();
    await cubit.markOnboardingSeen();
    if (!mounted) return;
    if (widget.isReplay) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    }
  }

  Future<void> _onPrimaryPressed(int currentIndex) async {
    if (currentIndex < OnboardingCubit.totalSlides - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      return;
    }

    final cubit = context.read<OnboardingCubit>();
    await cubit.markOnboardingSeen();
    if (!mounted) return;
    if (widget.isReplay) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      Navigator.of(context).pushNamed(AppRoutes.routines);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentIndex = context.watch<OnboardingCubit>().state;
    final isLast = currentIndex == OnboardingCubit.totalSlides - 1;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppDimens.space8,
                  right: AppDimens.space12,
                ),
                child: TextButton(
                  onPressed: _onSkip,
                  child: Text(
                    'Skip',
                    style: AppTextStyles.button(scheme.onSurfaceVariant),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: context.read<OnboardingCubit>().onPageChanged,
                children: const [
                  OnboardingPage(
                    title: 'Track every rep, beat last time.',
                    body:
                        "Last workout's numbers sit right next to today's boxes.",
                    illustration: Slide1LastTimeIllustration(),
                  ),
                  OnboardingPage(
                    title: 'Plan your week',
                    body: 'Set exercises for each day in Manage Routines.',
                    illustration: Slide2RoutineIllustration(),
                  ),
                  OnboardingPage(
                    title: 'Log at the gym',
                    body:
                        'Open Home, expand a card, enter reps & weight, tap Done.',
                    illustration: Slide3LogSetIllustration(),
                  ),
                  OnboardingPage(
                    title: 'See progress',
                    body:
                        'History shows every workout and your strength charts.',
                    illustration: Slide4ProgressChartIllustration(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.pageMargin,
                AppDimens.space12,
                AppDimens.pageMargin,
                AppDimens.space24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PageDots(
                    count: OnboardingCubit.totalSlides,
                    currentIndex: currentIndex,
                  ),
                  const SizedBox(height: AppDimens.space16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _onPrimaryPressed(currentIndex),
                      child: Text(isLast ? 'Set up my first routine' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
