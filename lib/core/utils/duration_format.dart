import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';

/// Shared duration and logged-exercise formatting helpers used across
/// History, Day detail, Summary, and Exercise detail.
abstract final class DurationFormat {
  /// Formats workout duration like "1 h 15 min" or "42 min".
  static String formatWorkoutDuration(Duration duration) {
    if (duration.isNegative) return '—';
    final totalMinutes = duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0 && minutes > 0) return '$hours h $minutes min';
    if (hours > 0) return '$hours h';
    if (totalMinutes > 0) return '$totalMinutes min';
    final secs = duration.inSeconds;
    return '${secs}s';
  }

  /// Formats seconds as "mm:ss" (or "h:mm:ss" when >= 1 hour).
  static String formatTimerSeconds(int totalSeconds) {
    if (totalSeconds < 0) return '0:00';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Formats seconds compactly for sets_time like "1:00" or "0:45".
  static String formatCompactSeconds(int totalSeconds) {
    if (totalSeconds < 0) return '0:00';
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Shared formatter for all 8 tracking types across History, Day detail,
/// Summary, and Exercise detail.
String formatLoggedExercise(
  TrackingType trackingType,
  List<SetLog> sets, {
  WeightUnit unit = WeightUnit.kg,
}) {
  final working = sets.where((s) => !s.isWarmup && !s.isEmpty).toList();
  if (working.isEmpty) return '—';

  switch (trackingType) {
    case TrackingType.weightReps:
      final top = working.reduce(
        (a, b) =>
            (a.weightKg > b.weightKg ||
                (a.weightKg == b.weightKg && a.reps > b.reps))
            ? a
            : b,
      );
      return '${working.length} × ${top.reps} @ ${UnitConverter.formatWeight(top.weightKg, unit)}';

    case TrackingType.repsOnly:
      final topReps = working
          .map((s) => s.reps)
          .reduce((a, b) => a > b ? a : b);
      return '${working.length} × $topReps reps';

    case TrackingType.setsTime:
      final parts = working
          .map(
            (s) => DurationFormat.formatCompactSeconds(s.effectiveDurationSec),
          )
          .join(' / ');
      final setWord = working.length == 1 ? 'set' : 'sets';
      return '${working.length} $setWord · $parts';

    case TrackingType.time:
      final totalSec = working.fold<int>(
        0,
        (sum, s) => sum + s.effectiveDurationSec,
      );
      return DurationFormat.formatTimerSeconds(totalSec);

    case TrackingType.treadmill:
      final s = working.first;
      final parts = <String>[
        DurationFormat.formatTimerSeconds(s.effectiveDurationSec),
        if (s.effectiveDistanceKm > 0)
          '${s.effectiveDistanceKm.toStringAsFixed(2)} km',
        if (s.speedKmh != null && s.speedKmh! > 0)
          '${s.speedKmh!.toStringAsFixed(1)} km/h',
        if (s.inclinePct != null && s.inclinePct! > 0)
          '${s.inclinePct!.toStringAsFixed(0)}% incline',
        if (s.caloriesKcal != null && s.caloriesKcal! > 0)
          '${s.caloriesKcal} kcal',
      ];
      return parts.join(' · ');

    case TrackingType.elliptical:
      final s = working.first;
      final parts = <String>[
        DurationFormat.formatTimerSeconds(s.effectiveDurationSec),
        if (s.level != null && s.level! > 0) 'Level ${s.level}',
        if (s.caloriesKcal != null && s.caloriesKcal! > 0)
          '${s.caloriesKcal} kcal',
      ];
      return parts.join(' · ');

    case TrackingType.stairClimber:
      final s = working.first;
      final parts = <String>[
        DurationFormat.formatTimerSeconds(s.effectiveDurationSec),
        if (s.level != null && s.level! > 0) 'Level ${s.level}',
        if (s.floors != null && s.floors! > 0) '${s.floors} floors',
        if (s.caloriesKcal != null && s.caloriesKcal! > 0)
          '${s.caloriesKcal} kcal',
      ];
      return parts.join(' · ');

    case TrackingType.distanceTime:
      final s = working.first;
      final parts = <String>[
        DurationFormat.formatTimerSeconds(s.effectiveDurationSec),
        if (s.effectiveDistanceKm > 0)
          '${s.effectiveDistanceKm.toStringAsFixed(2)} km',
      ];
      return parts.join(' · ');
  }
}
