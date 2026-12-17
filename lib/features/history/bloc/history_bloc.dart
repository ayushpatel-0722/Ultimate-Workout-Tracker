import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_event.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc({required HistoryRepository historyRepository})
    : _historyRepository = historyRepository,
      super(const HistoryLoading()) {
    on<LoadHistory>(_onLoad);
    on<SwitchHistoryView>(_onSwitchView);
    on<SearchHistory>(_onSearch);
    on<ApplyHistoryFilter>(_onApplyFilter);
    on<LoadMoreSessions>(_onLoadMore);
    on<ChangeCalendarMonth>(_onChangeMonth);
    on<SelectCalendarDate>(_onSelectDate);
  }

  final HistoryRepository _historyRepository;
  static const int _pageSize = 30;

  HistoryViewMode _viewMode = HistoryViewMode.list;
  HistoryFilter _filter = const HistoryFilter();
  late DateTime _calendarMonth = _firstOfMonth(DateTime.now());
  late DateTime _selectedDate = _dateOnly(DateTime.now());
  Timer? _searchDebounce;

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  Future<void> _onLoad(LoadHistory event, Emitter<HistoryState> emit) async {
    await _emitLoaded(emit);
  }

  Future<void> _onSwitchView(
    SwitchHistoryView event,
    Emitter<HistoryState> emit,
  ) async {
    _viewMode = event.mode;
    final current = state;
    if (current is HistoryLoaded) {
      emit(current.copyWith(viewMode: _viewMode));
    } else {
      await _emitLoaded(emit);
    }
  }

  Future<void> _onSearch(
    SearchHistory event,
    Emitter<HistoryState> emit,
  ) async {
    _filter = _filter.copyWith(searchQuery: event.query);
    _searchDebounce?.cancel();
    final completer = Completer<void>();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
    if (!isClosed) {
      await _emitLoaded(emit);
    }
  }

  Future<void> _onApplyFilter(
    ApplyHistoryFilter event,
    Emitter<HistoryState> emit,
  ) async {
    _filter = event.filter.copyWith(searchQuery: _filter.searchQuery);
    await _emitLoaded(emit);
  }

  Future<void> _onLoadMore(
    LoadMoreSessions event,
    Emitter<HistoryState> emit,
  ) async {
    final current = state;
    if (current is! HistoryLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    final nextPage = await _historyRepository.getSessions(
      _filter,
      limit: _pageSize,
      offset: current.sessions.length,
    );
    emit(
      current.copyWith(
        sessions: [...current.sessions, ...nextPage],
        hasMore: nextPage.length == _pageSize,
        isLoadingMore: false,
      ),
    );
  }

  Future<void> _onChangeMonth(
    ChangeCalendarMonth event,
    Emitter<HistoryState> emit,
  ) async {
    final nowMonth = _firstOfMonth(DateTime.now());
    final requested = _firstOfMonth(event.month);
    if (requested.isAfter(nowMonth)) return;

    _calendarMonth = requested;
    final current = state;
    if (current is HistoryLoaded) {
      final dates = await _historyRepository.getSessionDates(_calendarMonth);
      emit(
        current.copyWith(
          calendarMonth: _calendarMonth,
          workoutDatesInMonth: dates,
        ),
      );
    } else {
      await _emitLoaded(emit);
    }
  }

  Future<void> _onSelectDate(
    SelectCalendarDate event,
    Emitter<HistoryState> emit,
  ) async {
    _selectedDate = _dateOnly(event.date);
    final current = state;
    if (current is HistoryLoaded) {
      final daySessions = await _historyRepository.getSessionsForDate(
        _selectedDate,
      );
      emit(
        current.copyWith(
          selectedDate: _selectedDate,
          selectedDateSessions: daySessions,
        ),
      );
    } else {
      await _emitLoaded(emit);
    }
  }

  Future<void> _emitLoaded(Emitter<HistoryState> emit) async {
    try {
      final sessions = await _historyRepository.getSessions(
        _filter,
        limit: _pageSize,
        offset: 0,
      );
      final totalAll = await _historyRepository.countSessions(
        const HistoryFilter(),
      );
      final dates = await _historyRepository.getSessionDates(_calendarMonth);
      final daySessions = await _historyRepository.getSessionsForDate(
        _selectedDate,
      );
      final streak = await _historyRepository.getStreak();

      emit(
        HistoryLoaded(
          viewMode: _viewMode,
          filter: _filter,
          sessions: sessions,
          hasMore: sessions.length == _pageSize,
          isLoadingMore: false,
          hasAnySessionsAtAll: totalAll > 0,
          calendarMonth: _calendarMonth,
          selectedDate: _selectedDate,
          workoutDatesInMonth: dates,
          selectedDateSessions: daySessions,
          streak: streak,
        ),
      );
    } catch (e) {
      emit(HistoryError(e.toString()));
    }
  }

  DateTime _firstOfMonth(DateTime d) => DateTime(d.year, d.month, 1);
  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
