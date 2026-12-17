import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_bloc.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_event.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_state.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_cubit.dart';
import 'package:ultimateworkouttracker/features/body/view/choose_fields_screen.dart';
import 'package:ultimateworkouttracker/features/body/view/measurement_form_screen.dart';
import 'package:ultimateworkouttracker/features/body/widgets/body_compare_tab.dart';
import 'package:ultimateworkouttracker/features/body/widgets/body_history_tab.dart';
import 'package:ultimateworkouttracker/features/body/widgets/body_overview_tab.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class BodyScreen extends StatelessWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BodyBloc>(
          create: (_) => getIt<BodyBloc>()..add(const LoadBody()),
        ),
        BlocProvider<CompareCubit>(
          create: (_) => getIt.isRegistered<CompareCubit>()
              ? getIt<CompareCubit>()
              : CompareCubit(),
        ),
      ],
      child: const _BodyView(),
    );
  }
}

class _BodyView extends StatefulWidget {
  const _BodyView();

  @override
  State<_BodyView> createState() => _BodyViewState();
}

class _BodyViewState extends State<_BodyView> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _tabIndexNotifier = ValueNotifier<int>(0);
  final GlobalKey _compareShareKey = GlobalKey();

  @override
  void dispose() {
    _pageController.dispose();
    _tabIndexNotifier.dispose();
    super.dispose();
  }

  void _switchToTab(int idx) {
    _tabIndexNotifier.value = idx;
    _pageController.animateToPage(
      idx,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openForm(BuildContext context, {String? entryId}) async {
    final saved = await Navigator.of(context).push<bool>(
      AppPageRoute<bool>(
        builder: (_) => MeasurementFormScreen(entryId: entryId),
      ),
    );
    if (saved == true && context.mounted) {
      context.read<BodyBloc>().add(const LoadBody());
    }
  }

  Future<void> _shareCompareImage(BuildContext context) async {
    try {
      final boundary =
          _compareShareKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final tempDir = await getTemporaryDirectory();
      final file = File(p.join(tempDir.path, 'body_compare.png'));
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'My Body comparison'),
      );
    } catch (_) {
      // Ignore share errors in unsupported test environments.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.select<SettingsCubit?, AppSettings>(
      (c) => c?.state ?? const AppSettings(),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }
      },
      child: BlocConsumer<BodyBloc, BodyState>(
        listener: (context, state) {
          if (state is BodyLoaded) {
            context.read<CompareCubit>().setEntries(
              state.entries,
              bodyGoal: settings.bodyGoal,
            );
          }
        },
        builder: (context, state) {
          final loaded = state is BodyLoaded ? state : null;
          final selectMode = loaded?.selectMode ?? false;

          return ValueListenableBuilder<int>(
            valueListenable: _tabIndexNotifier,
            builder: (context, tabIndex, _) {
              return Scaffold(
                drawer: selectMode
                    ? null
                    : const AppDrawer(currentRoute: AppRoutes.myBody),
                appBar: _buildAppBar(
                  context,
                  loaded,
                  selectMode,
                  tabIndex,
                  l10n,
                ),
                floatingActionButton: selectMode
                    ? null
                    : _buildFab(context, l10n),
                body: _buildBody(
                  context,
                  state,
                  settings,
                  selectMode,
                  tabIndex,
                  l10n,
                ),
              );
            },
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    BodyLoaded? loaded,
    bool selectMode,
    int tabIndex,
    AppLocalizations l10n,
  ) {
    return AppBar(
      leading: selectMode
          ? AppIconButton(
              icon: Icons.close_outlined,
              tooltip: 'Cancel selection',
              onPressed: () =>
                  context.read<BodyBloc>().add(const ToggleSelectMode()),
            )
          : null,
      title: Text(
        selectMode ? '${loaded!.selectedIds.length} selected' : l10n.bodyTitle,
      ),
      actions: [
        if (!selectMode && tabIndex == 0)
          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert_outlined),
            onSelected: (v) {
              if (v == 'fields') {
                Navigator.of(context).push(
                  AppPageRoute<void>(
                    builder: (_) => const ChooseFieldsScreen(),
                  ),
                );
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'fields',
                child: Text(l10n.bodyChooseFields),
              ),
            ],
          ),
        if (!selectMode && tabIndex == 1 && loaded != null)
          AppButtonText(
            label: l10n.bodySelect,
            onPressed: () =>
                context.read<BodyBloc>().add(const ToggleSelectMode()),
          ),
        if (!selectMode && tabIndex == 2 && loaded != null)
          AppIconButton(
            icon: Icons.share_outlined,
            tooltip: 'Share comparison',
            onPressed: () => _shareCompareImage(context),
          ),
      ],
    );
  }

  Widget _buildFab(BuildContext context, AppLocalizations l10n) {
    final sc = SizeConfig.instance;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: sc.setHeight(AppSpacing.largeButtonHeight),
      child: FloatingActionButton.extended(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(sc.radius(AppSpacing.cardRadius)),
        ),
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_outlined),
        label: Text(l10n.bodyAddMeasurement),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BodyState state,
    AppSettings settings,
    bool selectMode,
    int tabIndex,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    return Column(
      children: [
        if (!selectMode)
          Padding(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.pageMargin),
              sc.setHeight(AppSpacing.sm),
              sc.setWidth(AppSpacing.pageMargin),
              sc.setHeight(AppSpacing.sm),
            ),
            child: AppSegmentedToggle(
              labels: [
                l10n.bodyOverviewTab,
                l10n.bodyHistoryTab,
                l10n.bodyCompareTab,
              ],
              selectedIndex: tabIndex,
              onChanged: _switchToTab,
            ),
          ),
        Expanded(
          child: AppStateSwitcher(
            child: switch (state) {
              BodyLoading() => const KeyedSubtree(
                key: ValueKey('body_loading'),
                child: AppScreenSkeleton(layout: AppSkeletonLayout.body),
              ),
              BodyError(:final message) => KeyedSubtree(
                key: const ValueKey('body_error'),
                child: AppEmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load body data',
                  subtitle: message,
                  actionLabel: l10n.commonRetry,
                  onAction: () => context.read<BodyBloc>().add(const LoadBody()),
                ),
              ),
              BodyEmpty() => KeyedSubtree(
                key: const ValueKey('body_empty'),
                child: AppEmptyState(
                  icon: Icons.monitor_weight_outlined,
                  title: l10n.bodyEmptyTitle,
                  subtitle: l10n.bodyEmptySubtitle,
                  actionLabel: l10n.bodyAddMeasurement,
                  onAction: () => _openForm(context),
                ),
              ),
              BodyLoaded() => KeyedSubtree(
                key: const ValueKey('body_loaded'),
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => _tabIndexNotifier.value = i,
                  children: [
                    BodyOverviewTab(state: state, settings: settings),
                    BodyHistoryTab(
                      state: state,
                      settings: settings,
                      onEditEntry: (id) => _openForm(context, entryId: id),
                      onCompareSelected: () => _switchToTab(2),
                    ),
                    BodyCompareTab(
                      state: state,
                      settings: settings,
                      compareShareKey: _compareShareKey,
                    ),
                  ],
                ),
              ),
            },
          ),
        ),
      ],
    );
  }
}
