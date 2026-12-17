import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_event.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

final class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

final class HistoryLoaded extends HistoryState {
  const HistoryLoaded({
    required this.viewMode,
    required this.filter,
    required this.sessions,
    required this.hasMore,
    required this.isLoadingMore,
    required this.hasAnySessionsAtAll,
    required this.calendarMonth,
    required this.selectedDate,
    required this.workoutDatesInMonth,
    required this.selectedDateSessions,
    required this.streak,
  });

  final HistoryViewMode viewMode;
  final HistoryFilter filter;
  final List<SessionSummary> sessions;
  final bool hasMore;
  final bool isLoadingMore;
  final bool hasAnySessionsAtAll;
  final DateTime calendarMonth;
  final DateTime selectedDate;
  final Set<DateTime> workoutDatesInMonth;
  final List<SessionSummary> selectedDateSessions;
  final StreakInfo streak;

  HistoryLoaded copyWith({
    HistoryViewMode? viewMode,
    HistoryFilter? filter,
    List<SessionSummary>? sessions,
    bool? hasMore,
    bool? isLoadingMore,
    bool? hasAnySessionsAtAll,
    DateTime? calendarMonth,
    DateTime? selectedDate,
    Set<DateTime>? workoutDatesInMonth,
    List<SessionSummary>? selectedDateSessions,
    StreakInfo? streak,
  }) {
    return HistoryLoaded(
      viewMode: viewMode ?? this.viewMode,
      filter: filter ?? this.filter,
      sessions: sessions ?? this.sessions,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasAnySessionsAtAll: hasAnySessionsAtAll ?? this.hasAnySessionsAtAll,
      calendarMonth: calendarMonth ?? this.calendarMonth,
      selectedDate: selectedDate ?? this.selectedDate,
      workoutDatesInMonth: workoutDatesInMonth ?? this.workoutDatesInMonth,
      selectedDateSessions: selectedDateSessions ?? this.selectedDateSessions,
      streak: streak ?? this.streak,
    );
  }

  @override
  List<Object?> get props => [
    viewMode,
    filter,
    sessions,
    hasMore,
    isLoadingMore,
    hasAnySessionsAtAll,
    calendarMonth,
    selectedDate,
    workoutDatesInMonth,
    selectedDateSessions,
    streak,
  ];
}

final class HistoryError extends HistoryState {
  const HistoryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
