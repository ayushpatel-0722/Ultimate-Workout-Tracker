import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_categories.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';
import 'package:ultimateworkouttracker/core/seed/routine_templates.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';

void main() {
  group('Seed library v3 (260 exercises across 12 categories)', () {
    test('Has exact 12 categories in sort_order 1..12', () {
      expect(SeedCategories.items.length, 12);
      expect(
        SeedCategories.items.map((c) => c.name).toList(),
        [
          'Chest',
          'Back',
          'Shoulders',
          'Biceps',
          'Triceps',
          'Forearms',
          'Legs',
          'Calves',
          'Abs / Core',
          'Cardio',
          'Full Body / Functional',
          'Stretching / Mobility',
        ],
      );
      for (var i = 0; i < 12; i++) {
        expect(SeedCategories.items[i].sortOrder, i + 1);
      }
    });

    test('Has 260 exercises matching exact category counts and unique IDs/names', () {
      expect(SeedExercises.items.length, 260);

      final countsByCategory = <String, int>{};
      final seenIds = <String>{};
      final seenCategoryNames = <String>{};

      for (final item in SeedExercises.items) {
        expect(seenIds.add(item.id), isTrue, reason: 'Duplicate ID: ${item.id}');
        final key = '${item.categoryId}::${item.name.trim().toLowerCase()}';
        expect(
          seenCategoryNames.add(key),
          isTrue,
          reason: 'Duplicate name in category: $key',
        );
        countsByCategory[item.categoryName] =
            (countsByCategory[item.categoryName] ?? 0) + 1;
      }

      expect(countsByCategory, {
        'Chest': 27,
        'Back': 27,
        'Shoulders': 24,
        'Biceps': 19,
        'Triceps': 19,
        'Forearms': 11,
        'Legs': 36,
        'Calves': 8,
        'Abs / Core': 27,
        'Cardio': 19,
        'Full Body / Functional': 22,
        'Stretching / Mobility': 21,
      });
    });

    test('Default sets/reps/duration/distance rules hold for every seed row', () {
      final now = DateTime(2026, 12, 18);
      for (final item in SeedExercises.items) {
        expect(
          EquipmentOptions.all.contains(item.equipment),
          isTrue,
          reason: 'Unknown equipment "${item.equipment}" on ${item.name}',
        );
        expect(item.description.trim().isNotEmpty, isTrue);

        if (item.trackingType == TrackingType.weightReps ||
            item.trackingType == TrackingType.repsOnly) {
          final expectedSets =
              item.categoryName == 'Stretching / Mobility' ? 2 : 3;
          expect(
            item.defaultSets,
            expectedSets,
            reason: '${item.name} expected $expectedSets sets',
          );
          expect(
            item.defaultReps,
            12,
            reason: '${item.name} expected 12 reps',
          );
        } else {
          expect(
            item.defaultReps,
            isNull,
            reason: '${item.name} is time-based so defaultReps must be null',
          );
          expect(
            item.defaultDurationSec != null || item.defaultDistanceM != null,
            isTrue,
            reason: '${item.name} missing duration/distance target',
          );
        }

        // Verify JSON notes round-trip through Exercise.fromMap
        final row = {
          'id': item.id,
          'name': item.name,
          'category_id': item.categoryId,
          'notes': item.encodeNotes(),
          'is_custom': 0,
          'created_at': now.millisecondsSinceEpoch,
          'updated_at': now.millisecondsSinceEpoch,
        };
        final ex = Exercise.fromMap(row);
        expect(ex.name, item.name);
        expect(ex.categoryId, item.categoryId);
        expect(ex.equipment, item.equipment);
        expect(ex.trackingType, item.trackingType);
        expect(ex.defaultSets, item.defaultSets);
        expect(ex.defaultReps, item.defaultReps);
        expect(ex.defaultDurationSec, item.defaultDurationSec);
        expect(ex.defaultDistanceM, item.defaultDistanceM);
        expect(ex.targetText, item.targetText);
        expect(ex.description, item.description);
        expect(ex.isCustom, isFalse);
        expect(ex.isArchived, isFalse);
      }
    });

    test('All 15 specified renames and RoutineTemplates names exist in library', () {
      final libraryNames = {
        for (final s in SeedExercises.items) s.name.toLowerCase(),
      };
      const expectedRenamedTargets = [
        'Decline Barbell Bench Press',
        'Flat Dumbbell Fly',
        'Cable Crossover (High to Low)',
        'Lat Pulldown (Wide Grip)',
        'Dumbbell Front Raise',
        'Rear Delt Fly (Dumbbell)',
        'Upright Row (Barbell)',
        'Preacher Curl Machine',
        'Cable Curl (Straight Bar)',
        'Triceps Pushdown (Straight Bar)',
        'Skull Crusher (EZ-Bar)',
        'Barbell Wrist Curl',
        'Barbell Hip Thrust',
        'Standing Calf Raise Machine',
        'Stationary Cycling (Upright)',
      ];
      for (final target in expectedRenamedTargets) {
        expect(
          libraryNames.contains(target.toLowerCase()),
          isTrue,
          reason: 'Missing renamed target: $target',
        );
      }

      for (final tpl in RoutineTemplates.all) {
        for (final day in tpl.days) {
          for (final ex in day.exercises) {
            expect(
              libraryNames.contains(ex.exerciseName.toLowerCase()),
              isTrue,
              reason: 'Template "${tpl.name}" references missing "${ex.exerciseName}"',
            );
          }
        }
      }
    });
  });
}
