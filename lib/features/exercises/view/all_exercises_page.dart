import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_bloc.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_event.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_state.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercise_detail_page.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercise_form_page.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/category_filter_chips.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/exercise_list_tile.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/sticky_section_header.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class AllExercisesPage extends StatelessWidget {
  const AllExercisesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExercisesBloc>(
      create: (_) => getIt<ExercisesBloc>()..add(const LoadExercises()),
      child: const _AllExercisesView(),
    );
  }
}

class _AllExercisesView extends StatefulWidget {
  const _AllExercisesView();

  @override
  State<_AllExercisesView> createState() => _AllExercisesViewState();
}

class _AllExercisesViewState extends State<_AllExercisesView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }
      },
      child: BlocBuilder<ExercisesBloc, ExercisesState>(
        builder: (context, state) {
          final loaded = state is ExercisesLoaded ? state : null;
          return Scaffold(
            drawer: const AppDrawer(currentRoute: AppRoutes.exercises),
            appBar: _buildAppBar(context, loaded, l10n),
            floatingActionButton: _buildFab(context, loaded),
            body: _buildBody(context, state, l10n),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    ExercisesLoaded? loaded,
    AppLocalizations l10n,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.exercisesTitle),
          if (loaded != null)
            Text(
              '${loaded.totalNonArchivedCount} exercises',
              style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
            ),
        ],
      ),
      actions: [
        if (loaded != null)
          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert_outlined),
            onSelected: (value) {
              if (value == 'toggle_archived') {
                context.read<ExercisesBloc>().add(
                  ToggleShowArchived(!loaded.showArchived),
                );
              }
            },
            itemBuilder: (_) => [
              CheckedPopupMenuItem<String>(
                value: 'toggle_archived',
                checked: loaded.showArchived,
                child: Text(l10n.exercisesShowArchived),
              ),
            ],
          ),
      ],
    );
  }

  Widget? _buildFab(BuildContext context, ExercisesLoaded? loaded) {
    if (loaded == null) return null;
    final sc = SizeConfig.instance;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: sc.setWidth(AppSpacing.largeButtonHeight),
      height: sc.setWidth(AppSpacing.largeButtonHeight),
      child: FloatingActionButton(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: const CircleBorder(),
        onPressed: () => _openCreateForm(
          context,
          initialCategoryId: loaded.selectedCategoryId,
        ),
        child: const Icon(Icons.add_outlined),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ExercisesState state,
    AppLocalizations l10n,
  ) {
    final child = switch (state) {
      ExercisesLoading() => const KeyedSubtree(
        key: ValueKey('exercises_loading'),
        child: AppScreenSkeleton(layout: AppSkeletonLayout.exercises),
      ),
      ExercisesError(:final message) => KeyedSubtree(
        key: const ValueKey('exercises_error'),
        child: AppEmptyState(
          icon: Icons.error_outline,
          title: 'Could not load exercises',
          subtitle: message,
          actionLabel: l10n.commonRetry,
          onAction: () =>
              context.read<ExercisesBloc>().add(const LoadExercises()),
        ),
      ),
      ExercisesLoaded() => KeyedSubtree(
        key: const ValueKey('exercises_loaded'),
        child: _buildLoaded(context, state, l10n),
      ),
    };
    return AppStateSwitcher(child: child);
  }

  Widget _buildLoaded(
    BuildContext context,
    ExercisesLoaded state,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    final bloc = context.read<ExercisesBloc>();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildSearchField(sc, bloc, l10n)),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: sc.setHeight(AppSpacing.sm)),
            child: CategoryFilterChips(
              categories: state.categories,
              selectedCategoryId: state.selectedCategoryId,
              onSelected: (catId) => bloc.add(FilterByCategory(catId)),
            ),
          ),
        ),
        if (state.sections.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyResults(context, state),
          )
        else ...[
          for (final section in state.sections)
            _buildSectionSliver(context, section, sc),
          SliverToBoxAdapter(
            child: SizedBox(height: sc.setHeight(AppSpacing.fabClearance)),
          ),
        ],
      ],
    );
  }

  Widget _buildSearchField(
    SizeConfig sc,
    ExercisesBloc bloc,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        sc.setWidth(AppSpacing.pageMargin),
        sc.setHeight(AppSpacing.sm),
        sc.setWidth(AppSpacing.pageMargin),
        sc.setHeight(AppSpacing.sm),
      ),
      child: AppTextField(
        controller: _searchController,
        hintText: l10n.exercisesSearchHint,
        prefixIcon: const Icon(Icons.search_outlined),
        onChanged: (q) => bloc.add(SearchExercises(q)),
        suffixIcon: _searchController.text.isNotEmpty
            ? AppIconButton(
                icon: Icons.close_outlined,
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  bloc.add(const SearchExercises(''));
                },
              )
            : null,
      ),
    );
  }

  Widget _buildEmptyResults(BuildContext context, ExercisesLoaded state) {
    final trimmed = state.searchQuery.trim();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppEmptyState(
          icon: Icons.search_off_outlined,
          title: trimmed.isNotEmpty
              ? 'No exercises match "$trimmed"'
              : 'No exercises found',
          subtitle: 'Try another filter or create a custom exercise.',
        ),
        if (trimmed.isNotEmpty)
          AppButtonText(
            label: '+ Create "$trimmed"',
            onPressed: () => _openCreateForm(
              context,
              initialCategoryId: state.selectedCategoryId,
              initialName: trimmed,
            ),
          ),
      ],
    );
  }

  Widget _buildSectionSliver(
    BuildContext context,
    ExerciseCategorySection section,
    SizeConfig sc,
  ) {
    return SliverMainAxisGroup(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: StickySectionHeader(
            title: section.categoryName,
            count: section.items.length,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.pageMargin),
              0,
              sc.setWidth(AppSpacing.pageMargin),
              sc.setHeight(AppSpacing.md),
            ),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < section.items.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ExerciseListTile(
                      exercise: section.items[i].exercise,
                      onTap: () =>
                          _openDetail(context, section.items[i].exercise.id),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openCreateForm(
    BuildContext context, {
    String? initialCategoryId,
    String? initialName,
  }) async {
    final savedId = await Navigator.of(context).push<String>(
      AppPageRoute<String>(
        builder: (_) => ExerciseFormPage(
          initialCategoryId: initialCategoryId,
          initialName: initialName,
        ),
      ),
    );
    if (savedId != null && context.mounted) {
      context.read<ExercisesBloc>().add(const RefreshExercises());
    }
  }

  Future<void> _openDetail(BuildContext context, String exerciseId) async {
    await Navigator.of(context).push<void>(
      AppPageRoute<void>(
        builder: (_) => ExerciseDetailPage(exerciseId: exerciseId),
      ),
    );
    if (context.mounted) {
      context.read<ExercisesBloc>().add(const RefreshExercises());
    }
  }
}
