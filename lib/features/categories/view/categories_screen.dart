import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_bloc.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_event.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_state.dart';
import 'package:ultimateworkouttracker/features/categories/widgets/category_card.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercise_detail_page.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = getIt<CategoriesBloc>();
    if (bloc.state is CategoriesLoading) {
      bloc.add(const LoadCategories());
    }
    return BlocProvider<CategoriesBloc>.value(
      value: bloc,
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatefulWidget {
  const _CategoriesView();

  @override
  State<_CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<_CategoriesView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openExerciseDetail(
    BuildContext context,
    String exerciseId,
  ) async {
    await Navigator.of(context).push<void>(
      AppPageRoute<void>(
        builder: (_) => ExerciseDetailPage(exerciseId: exerciseId),
      ),
    );
    if (context.mounted) {
      context.read<CategoriesBloc>().add(const RefreshCategories());
    }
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
      child: Scaffold(
        drawer: const AppDrawer(currentRoute: AppRoutes.categories),
        appBar: AppAppBar(title: l10n.categoriesTitle),
        body: BlocBuilder<CategoriesBloc, CategoriesState>(
          builder: (context, state) {
            final child = switch (state) {
              CategoriesLoading() => const KeyedSubtree(
                key: ValueKey('categories_loading'),
                child: AppScreenSkeleton(layout: AppSkeletonLayout.categories),
              ),
              CategoriesEmpty() => KeyedSubtree(
                key: const ValueKey('categories_empty'),
                child: AppEmptyState(
                  icon: Icons.category_outlined,
                  title: l10n.categoriesEmpty,
                  subtitle: 'Categories will appear once the database is seeded.',
                ),
              ),
              CategoriesError(:final message) => KeyedSubtree(
                key: const ValueKey('categories_error'),
                child: AppEmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load categories',
                  subtitle: message,
                  actionLabel: l10n.commonRetry,
                  onAction: () =>
                      context.read<CategoriesBloc>().add(const LoadCategories()),
                ),
              ),
              CategoriesLoaded() => KeyedSubtree(
                key: const ValueKey('categories_loaded'),
                child: _buildLoaded(context, state, l10n),
              ),
            };
            return AppStateSwitcher(child: child);
          },
        ),
      ),
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    CategoriesLoaded state,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final bloc = context.read<CategoriesBloc>();

    return RefreshIndicator(
      onRefresh: () async => bloc.add(const RefreshCategories()),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
        children: [
          Text(
            l10n.categoriesSubtitle(state.categories.length),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          AppSizedBox.h12,
          _buildSearchField(bloc, l10n),
          AppSizedBox.h12,
          if (state.filteredCategories.isEmpty)
            AppEmptyState(
              icon: Icons.search_off_outlined,
              title: l10n.categoriesNoMatch,
              subtitle: 'Try a different search term.',
            )
          else
            for (var i = 0; i < state.filteredCategories.length; i++) ...[
              AppStaggeredReveal(
                index: i,
                child: _buildCategoryItem(
                  context,
                  state,
                  state.filteredCategories[i],
                  bloc,
                ),
              ),
              if (i < state.filteredCategories.length - 1) AppSizedBox.h8,
            ],
        ],
      ),
    );
  }

  Widget _buildSearchField(CategoriesBloc bloc, AppLocalizations l10n) {
    return AppTextField(
      controller: _searchController,
      hintText: l10n.categoriesSearchHint,
      prefixIcon: const Icon(Icons.search_outlined),
      onChanged: (q) => bloc.add(SearchCategories(q)),
      suffixIcon: _searchController.text.isNotEmpty
          ? AppIconButton(
              icon: Icons.close_outlined,
              tooltip: 'Clear search',
              onPressed: () {
                _searchController.clear();
                bloc.add(const SearchCategories(''));
              },
            )
          : null,
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    CategoriesLoaded state,
    dynamic item,
    CategoriesBloc bloc,
  ) {
    final catId = item.category.id as String;
    return CategoryCard(
      item: item,
      isExpanded: state.expandedCategoryId == catId,
      isLoading: state.loadingCategoryId == catId,
      exercises: state.exercisesByCategory[catId] ?? const [],
      onToggle: () => bloc.add(ExpandCategory(catId)),
      onExerciseTap: (exId) => _openExerciseDetail(context, exId),
    );
  }
}
