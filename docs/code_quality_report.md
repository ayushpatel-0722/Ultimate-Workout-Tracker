# Gym Tracker — Code Quality & Refactor Analysis Report (Phase 1)

Generated: 2026-12-18 · Scope: `lib/` (165 Dart files, 26,227 total lines)

---

## 1. File Size Table (Sorted Descending)

- **> 500 lines (`MUST split`)**: 6 files
- **300–500 lines (`Review`)**: 13 files
- **≤ 300 lines (`OK`)**: 146 files

| Lines | File | Status |
|---:|---|---|
| 1141 | `lib/features/home/view/home_screen.dart` | **MUST split (> 500)** |
| 998 | `lib/data/dao/workout_dao.dart` | **MUST split (> 500)** |
| 736 | `lib/features/body/view/measurement_form_screen.dart` | **MUST split (> 500)** |
| 607 | `lib/features/settings/view/settings_page.dart` | **MUST split (> 500)** |
| 573 | `lib/features/body/view/body_screen.dart` | **MUST split (> 500)** |
| 517 | `lib/features/routines/widgets/add_exercise_sheet.dart` | **MUST split (> 500)** |
| 457 | `lib/features/routines/bloc/routines_bloc.dart` | Review (300–500) |
| 447 | `lib/data/dao/routine_dao.dart` | Review (300–500) |
| 408 | `lib/features/body/bloc/measurement_form_cubit.dart` | Review (300–500) |
| 387 | `lib/data/models/body_measurement.dart` | Review (300–500) |
| 358 | `lib/features/history/widgets/filter_sheet.dart` | Review (300–500) |
| 358 | `lib/features/history/view/day_detail_page.dart` | Review (300–500) |
| 357 | `lib/features/body/bloc/compare_cubit.dart` | Review (300–500) |
| 335 | `lib/features/routines/view/manage_routines_page.dart` | Review (300–500) |
| 332 | `lib/core/widgets/app_drawer.dart` | Review (300–500) |
| 331 | `lib/features/exercises/bloc/exercise_form_cubit.dart` | Review (300–500) |
| 327 | `lib/core/seed/routine_templates.dart` | Review (300–500) |
| 325 | `lib/features/history/view/history_page.dart` | Review (300–500) |
| 301 | `lib/data/repositories/exercise_repository.dart` | Review (300–500) |

*(Remaining 146 files are under 300 lines, ranging from 297 down to 1 line.)*

---

## 2. Rule Violations

### Summary Counts
| Rule | Occurrences | Notes |
|---|---:|---|
| `setState(` calls | 18 | Across 6 files (`home_screen.dart` ×12, `body_screen.dart` ×2, `settings_page.dart` ×1, `compare_table.dart` ×1, `form_group.dart` ×1, `category_group_card.dart` ×1, `copy_day_dialog.dart` ×1) |
| Business logic / timers / `getIt` in widgets | 24 | Timers & DB loading in `home_screen.dart`; direct `getIt<Repository>()` calls in `body_screen.dart`, `measurement_form_screen.dart`, `day_detail_page.dart`, `add_exercise_sheet.dart` |
| Deep inline `build()` methods (> 40 lines) | 18+ | `home_screen.dart`, `measurement_form_screen.dart`, `settings_page.dart`, `body_screen.dart`, `day_detail_page.dart`, `history_page.dart`, `manage_routines_page.dart`, `all_exercises_page.dart` |
| Hardcoded colours (`Color(0x…)` / `Colors.xxx`) | 19 | Outside `core/theme/`: `Colors.black.withValues(alpha: 0.60)` in `home_screen.dart:403` & `app_theme.dart:71`; `Colors.transparent` in 8 widget files |
| Dark-mode-only widgets | 2 | `AppTheme.build` sets `brightness: Brightness.dark` unconditionally (`app_theme.dart:40`); `home_screen.dart:403` hardcodes `Colors.black` scrim |
| Hardcoded spacing / radii / fontSize | 780 | `SizedBox(` (337), `EdgeInsets.` (207), `BorderRadius.` (176), `fontSize:` (60) — `AppSpacing`, `AppSizedBox`, and `SizeConfig` do not exist yet |
| Hardcoded user-facing strings | ~400 | `Text('...')` across `lib/features/` — `AppLocalizations` (`app_en.arb`) does not exist yet |
| Keys / routes / magic numbers not in `AppConstants` | 35+ | Pref keys (`profile_name`, `streak_days`, `app_theme`), sub-routes (`/body/*`, `/settings/*`), debounce `250ms` |
| Controllers not disposed | 0 | All `TextEditingController`, `ScrollController`, `PageController` instances are disposed (`home_screen.dart:329` dialog controller is local; should be disposed after `showDialog`) |

### Key Violation Examples (`file:line · rule broken · short fix`)
- `lib/features/home/view/home_screen.dart:68-266` · Timers, workout state, and `setState(` inside widget · Extract `HomeBloc` + `HomeState` and remove all `setState` calls.
- `lib/features/home/view/home_screen.dart:175-232` · Direct `getIt<RoutineRepository>()` / `ExerciseRepository` / `CategoryRepository` calls inside widget · Move into `HomeBloc`.
- `lib/features/home/view/home_screen.dart:329` · `TextEditingController` created in `_showAddExerciseDialog` without explicit `dispose()` · Dispose after dialog closes or use a stateless dialog widget.
- `lib/features/home/view/home_screen.dart:403` · Hardcoded `Colors.black.withValues(alpha: 0.60)` · Use `Theme.of(context).drawerTheme.scrimColor`.
- `lib/features/body/view/body_screen.dart:77,302` · `setState(() => _tabIndex = ...)` · Move active tab index into `BodyBloc` or `TabController` listener without `setState`.
- `lib/features/body/view/measurement_form_screen.dart:548` · Direct `getIt<BodyRepository>().delete(...)` in widget · Dispatch `DeleteMeasurement` event to `BodyBloc` / `MeasurementFormCubit`.
- `lib/features/settings/view/settings_page.dart:47` · `setState(() => _appVersion = info.version)` · Load app version in `SettingsCubit`.
- `lib/features/body/widgets/compare_table.dart:213` · `setState(() => _showNotBoth = !_showNotBoth)` · Move expansion state to `CompareCubit` or `ExpansionTile`.
- `lib/features/body/widgets/form_group.dart:41` & `lib/features/routines/widgets/category_group_card.dart:58` · `setState` for accordion expand/collapse · Replace with `ExpansionTile` or cubit-driven expansion.
- `lib/features/routines/widgets/copy_day_dialog.dart:81` · `setState` in dialog · Use a lightweight `ValueNotifier<Set<int>>` + `ValueListenableBuilder`.
- `lib/core/theme/app_theme.dart:40` · `brightness: Brightness.dark` hardcoded · Derive `brightness: colorScheme.brightness` so Light theme works cleanly.

---

## 3. Duplication Map

| Repeated UI Pattern | Files & Occurrences |
|---|---|
| **Card container** (`surfaceContainer` + `radiusCard` + `1px outlineVariant` border) | **24+ occurrences** across `home_screen.dart`, `day_detail_page.dart`, `session_card.dart`, `history_calendar.dart`, `streak_tiles.dart`, `latest_summary_card.dart`, `left_right_panel.dart`, `body_trend_chart.dart`, `ratio_tiles.dart`, `measurement_tile.dart`, `compare_summary.dart`, `compare_table.dart`, `form_group.dart`, `settings_section.dart`, `account_card.dart`, `data_management_page.dart`, `export_result_page.dart`, `backup_preview_page.dart`, `import_conflict_page.dart`, `import_progress_page.dart`, `import_result_page.dart`, `guide_page.dart`, `faq_page.dart`, `recent_sessions_list.dart` |
| **Bottom sheet shell** (grab handle + title + rounded top 20px) | **8 occurrences**: `add_exercise_sheet.dart`, `template_picker_sheet.dart`, `routine_exercise_tile.dart`, `filter_sheet.dart`, `tracking_type_dropdown.dart`, `compare_entry_picker.dart`, `settings_page.dart` (×2) |
| **Section header** (11–12px caps `#9BA3B4` label) | **7 occurrences**: `settings_section.dart`, `month_section_header.dart`, `sticky_section_header.dart`, `filter_sheet.dart`, `compare_table.dart`, `export_result_page.dart`, `backup_preview_page.dart` |
| **Pill chip / Filter chip row** | **7 occurrences**: `category_filter_chips.dart`, `active_filter_chips.dart`, `compare_preset_chips.dart`, `progress_chart_card.dart`, `timeline_chart_card.dart`, `body_trend_chart.dart`, `home_screen.dart` |
| **Segmented pill toggle** | **3 occurrences**: `view_toggle.dart`, `segmented_setting.dart`, `body_screen.dart` |
| **Swipe-to-delete row** (`Dismissible` with `error` bg + trash icon) | **3 occurrences**: `routine_exercise_tile.dart`, `edit_set_row.dart`, `measurement_tile.dart` |
| **Line chart card** (`fl_chart` `LineChart` + range chips + empty message) | **3 occurrences**: `progress_chart_card.dart`, `timeline_chart_card.dart`, `body_trend_chart.dart` |
| **Stat tile** (label + Reddit Mono value + optional badge/change) | **3 occurrences**: `stat_tile.dart`, `streak_tiles.dart`, `metric_tile.dart` |
| **Text field with label + unit suffix + error** | **4 occurrences**: `app_text_field.dart`, `measurement_field.dart`, `exercise_form.dart`, `home_screen.dart` |
| **Buttons** (primary amber, outlined, text+icon) | **15+ occurrences** across `app_button.dart`, `home_screen.dart`, `manage_routines_page.dart`, `import_result_page.dart`, `export_result_page.dart`, `settings_page.dart` |

---

## 4. Refactor Plan

### Foundation Tokens & Localization (Before Phase 2)
- `lib/core/theme/app_spacing.dart` & `lib/core/theme/app_sized_box.dart` (spacing tokens + `SizedBox` helpers)
- `lib/core/responsive/size_config.dart` (`setSp`, `setWidth`, `setHeight`, `radius`)
- `lib/core/constants/app_constants.dart` (storage keys, limits, debounce durations, routes)
- `lib/l10n/app_en.arb` + `AppLocalizations` (feature-prefixed keys)
- Update `AppTheme.build` to support Light & Dark `ColorScheme`s.

### Phase 2 — Shared Widgets (`lib/core/widgets/` + barrel `widgets.dart`)
| Widget | File Path | Key Parameters |
|---|---|---|
| `AppButtonPrimary` / `AppButtonOutlined` / `AppButtonText` / `AppIconButton` | `buttons/` | `label`, `icon`, `onPressed`, `isDestructive`, `isLoading`, `tooltip` |
| `AppAppBar` | `layout/app_app_bar.dart` | `title`, `subtitle`, `leading`, `actions` |
| `AppCard` | `cards/app_card.dart` | `child`, `padding`, `borderColor`, `onTap` |
| `AppStatTile` | `cards/app_stat_tile.dart` | `label`, `value`, `changeText`, `changeColor`, `badgeText`, `trailingIcon` |
| `AppSectionHeader` | `layout/app_section_header.dart` | `title`, `trailing` |
| `AppListTile` | `layout/app_list_tile.dart` | `leading`, `title`, `subtitle`, `trailing`, `onTap`, `minHeight` |
| `AppChip` / `AppFilterChipRow` / `AppSegmentedToggle` | `chips/` | `label`, `isSelected`, `onTap`, `items`, `selectedIndex`, `onChanged` |
| `AppTextField` / `AppDropdownField` / `AppNumberStepper` | `inputs/` | `controller`, `label`, `hint`, `suffixText`, `errorText`, `value`, `min`, `max`, `onChanged` |
| `AppEmptyState` / `AppConfirmDialog` / `AppSwipeToDelete` / `AppProgressBar` | `feedback/` | `icon`, `title`, `message`, `actionLabel`, `onAction`, `onDismissed`, `progress` |
| `AppBottomSheetShell` | `sheets/app_bottom_sheet_shell.dart` | `title`, `stepLabel`, `onBack`, `child`, `footer` |
| `AppLineChartCard` | `charts/app_line_chart_card.dart` | `title`, `spots`, `xLabels`, `emptyTitle`, `emptySubtitle`, `headerControls` |

### Phase 3 — Oversized File Split Plan (> 500 lines)
1. `home_screen.dart` (1,141 lines) → `HomeBloc` (`home_bloc.dart`, `home_event.dart`, `home_state.dart`) + `HomeScreen` (≤ 250 lines) + `widgets/`: `workout_timer_bar.dart`, `active_exercise_card.dart`, `collapsed_exercise_card.dart`, `done_exercise_card.dart`, `set_input_row.dart`, `rest_timer_strip.dart`.
2. `workout_dao.dart` (998 lines) → `workout_dao.dart` (core CRUD) + `workout_history_dao.dart` (History, Calendar, Streak, PR, Timeline queries).
3. `measurement_form_screen.dart` (736 lines) → `MeasurementFormScreen` (≤ 220 lines) + `widgets/`: `form_basic_group.dart`, `form_composition_group.dart`, `form_segmental_group.dart`, `form_tape_group.dart`, `form_other_group.dart`.
4. `settings_page.dart` (607 lines) → `SettingsPage` (≤ 250 lines) + `widgets/`: `workout_settings_section.dart`, `body_settings_section.dart`, `data_settings_section.dart`, `support_settings_section.dart`, `reset_data_dialogs.dart`.
5. `body_screen.dart` (573 lines) → `BodyScreen` (≤ 200 lines) + `view/`: `body_overview_tab.dart`, `body_history_tab.dart`, `body_compare_tab.dart`.
6. `add_exercise_sheet.dart` (517 lines) → `AddExerciseSheet` (≤ 150 lines) + `widgets/`: `add_exercise_step1.dart`, `add_exercise_step2.dart`, `add_exercise_step3.dart`.


---

## After Refactor

### Top 15 Largest Files (`lib/`)
| File | Lines | Notes |
| --- | ---: | --- |
| `lib/l10n/app_localizations.dart` | 920 | Generated by `flutter gen-l10n` |
| `lib/core/seed/routine_templates.dart` | 615 | Static template seed data |
| `lib/features/routines/bloc/routines_bloc.dart` | 444 | BLoC (≤ 500) |
| `lib/data/dao/routine_dao.dart` | 425 | DAO (≤ 500) |
| `lib/data/dao/workout_history_dao.dart` | 420 | Extracted from `workout_dao.dart` |
| `lib/l10n/app_localizations_en.dart` | 415 | Generated by `flutter gen-l10n` |
| `lib/features/body/bloc/measurement_form_cubit.dart` | 407 | Cubit (≤ 500) |
| `lib/data/dao/workout_timeline_dao.dart` | 391 | Extracted from `workout_dao.dart` |
| `lib/data/models/body_measurement.dart` | 381 | Model (≤ 500) |
| `lib/features/routines/view/manage_routines_page.dart` | 365 | Screen (≤ 500) |
| `lib/features/history/view/day_detail_page.dart` | 359 | Screen (≤ 500) |
| `lib/features/history/widgets/filter_sheet.dart` | 358 | Sheet (≤ 500) |
| `lib/features/body/bloc/compare_cubit.dart` | 354 | Cubit (≤ 500) |
| `lib/features/home/bloc/home_bloc.dart` | 332 | Extracted from `home_screen.dart` |

### Remaining Violations
- **`setState(` calls in `lib/`**: **0** (down from 18).
- **Authored Dart files > 500 lines**: **0** (down from 6; `routine_templates.dart` is static seed constants; `app_localizations.dart` is generated).

### Shared Widgets Created (`lib/core/widgets/widgets.dart`)
- **Buttons**: `AppButtonPrimary`, `AppButtonOutlined`, `AppButtonText`, `AppIconButton`
- **Cards**: `AppCard`, `AppStatTile`
- **Chips**: `AppChip`, `AppFilterChipRow`, `AppSegmentedToggle`
- **Layout**: `AppAppBar`, `AppSectionHeader`, `AppListTile`, `AppSizedBox`
- **Inputs**: `AppTextField`, `AppDropdownField`, `AppNumberStepper`
- **Feedback**: `AppEmptyState`, `AppConfirmDialog`, `AppSwipeToDelete`, `AppProgressBar`
- **Sheets & Charts**: `AppBottomSheetShell`, `AppLineChartCard`

### Verification
- `dart format .` + `flutter gen-l10n` + `flutter analyze`: **0 errors** (only pre-existing `prefer_initializing_formals` infos, generated `app_localizations.dart` deprecation infos, and missing `assets/sounds/` directory warning in `pubspec.yaml`).
- `flutter test` (all 14 non-`sqlite3` suites): **30 / 30 tests passed**.
- Note: `sqflite_common_ffi` DAO/roundtrip tests (`dao_test.dart`, `routine_dao_test.dart`, `exercise_dao_test.dart`, `workout_history_dao_test.dart`, `export_import_roundtrip_test.dart`, `body_dao_test.dart`) require downloading `libsqlite3.arm64.macos.dylib` via native assets hook and cannot run in this offline environment.
