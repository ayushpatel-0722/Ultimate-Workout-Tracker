import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

enum HistoryViewMode { list, calendar }

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

final class LoadHistory extends HistoryEvent {
  const LoadHistory();
}

final class SwitchHistoryView extends HistoryEvent {
  const SwitchHistoryView(this.mode);

  final HistoryViewMode mode;

  @override
  List<Object?> get props => [mode];
}

final class SearchHistory extends HistoryEvent {
  const SearchHistory(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ApplyHistoryFilter extends HistoryEvent {
  const ApplyHistoryFilter(this.filter);

  final HistoryFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class LoadMoreSessions extends HistoryEvent {
  const LoadMoreSessions();
}

final class ChangeCalendarMonth extends HistoryEvent {
  const ChangeCalendarMonth(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

final class SelectCalendarDate extends HistoryEvent {
  const SelectCalendarDate(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}
