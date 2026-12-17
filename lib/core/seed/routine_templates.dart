/// Pre-built weekly routine templates mapped to seeded exercise names.
class RoutineTemplateExercise {
  const RoutineTemplateExercise({
    required this.exerciseName,
    this.sets = 3,
    this.reps = 10,
  });

  final String exerciseName;
  final int sets;
  final int reps;
}

class RoutineTemplateDay {
  const RoutineTemplateDay({
    required this.weekday,
    required this.subtitle,
    this.isRestDay = false,
    this.exercises = const [],
  });

  final int weekday;
  final String subtitle;
  final bool isRestDay;
  final List<RoutineTemplateExercise> exercises;
}

class RoutineTemplate {
  const RoutineTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.days,
  });

  final String id;
  final String name;
  final String description;
  final List<RoutineTemplateDay> days;
}

abstract final class RoutineTemplates {
  static const List<RoutineTemplate> all = [
    defaultWeeklySplit,
    pushPullLegs,
    upperLower,
    broSplit,
    fullBody3Day,
    beginner,
  ];

  static RoutineTemplate? byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Default 6-day split seeded on first install and available as a template.
  static const RoutineTemplate defaultWeeklySplit = RoutineTemplate(
    id: 'default_split',
    name: 'Default 6-Day Split',
    description:
        'Mon/Thu Legs & Abs · Tue/Fri Chest, Triceps & Shoulders · Wed/Sat Back & Biceps (+ Cardio).',
    days: [
      RoutineTemplateDay(
        weekday: 1,
        subtitle: 'Legs + Abs',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Back Squat',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Leg Press',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Leg Extension',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Leg Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Hanging Leg Raise',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Plank',
            sets: 3,
            reps: 45,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 2,
        subtitle: 'Chest, Triceps & Shoulders',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bench Press',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Press',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Pec Deck (Machine Fly)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Overhead Barbell Press (Military Press)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Dumbbell Lateral Raise',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Triceps Pushdown (Rope)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Overhead Cable Extension (Rope)',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 3,
        subtitle: 'Back & Biceps',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Wide Grip)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bent-over Row',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Cable Row',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Straight-arm Pulldown',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Hammer Curl',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 4,
        subtitle: 'Legs + Abs',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Romanian Deadlift',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Bulgarian Split Squat',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Lying Leg Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Hip Thrust',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Cable Crunch',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Bicycle Crunch',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 5,
        subtitle: 'Chest, Triceps & Shoulders',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Incline Barbell Bench Press',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Flat Dumbbell Press',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Cable Fly (Mid)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Dumbbell Shoulder Press',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Cable Lateral Raise',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Skull Crusher (EZ-Bar)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Triceps Pushdown (Straight Bar)',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 6,
        subtitle: 'Cardio, Back & Biceps',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Treadmill Run / Walk',
            sets: 1,
            reps: 20,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Rowing Machine',
            sets: 1,
            reps: 15,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Pull-up',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'One-arm Dumbbell Row',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Close Grip)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'EZ-Bar Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Curl',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 7, subtitle: 'Rest', isRestDay: true),
    ],
  );

  static const RoutineTemplate pushPullLegs = RoutineTemplate(
    id: 'ppl',
    name: 'Push / Pull / Legs',
    description: '6-day split targeting pushing, pulling, and leg muscles.',
    days: [
      RoutineTemplateDay(
        weekday: 1,
        subtitle: 'Push (Chest, Shoulders, Triceps)',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bench Press',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Press',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Overhead Barbell Press (Military Press)',
            sets: 3,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Dumbbell Lateral Raise',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Triceps Pushdown (Straight Bar)',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 2,
        subtitle: 'Pull (Back, Biceps)',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Deadlift',
            sets: 4,
            reps: 6,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Wide Grip)',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bent-over Row',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(exerciseName: 'Face Pull', sets: 3, reps: 15),
          RoutineTemplateExercise(
            exerciseName: 'Hammer Curl',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 3,
        subtitle: 'Legs & Core',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Back Squat',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Romanian Deadlift',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(exerciseName: 'Leg Press', sets: 3, reps: 12),
          RoutineTemplateExercise(
            exerciseName: 'Standing Calf Raise Machine',
            sets: 4,
            reps: 15,
          ),
          RoutineTemplateExercise(exerciseName: 'Plank', sets: 3, reps: 60),
        ],
      ),
      RoutineTemplateDay(
        weekday: 4,
        subtitle: 'Push',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Press',
            sets: 4,
            reps: 10,
          ),
          RoutineTemplateExercise(exerciseName: 'Cable Fly (Mid)', sets: 3, reps: 12),
          RoutineTemplateExercise(
            exerciseName: 'Overhead Barbell Press (Military Press)',
            sets: 3,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Triceps Dips',
            sets: 3,
            reps: 10,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 5,
        subtitle: 'Pull',
        exercises: [
          RoutineTemplateExercise(exerciseName: 'Pull-Up', sets: 3, reps: 8),
          RoutineTemplateExercise(
            exerciseName: 'Seated Cable Row',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Wide Grip)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Curl',
            sets: 3,
            reps: 10,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 6,
        subtitle: 'Legs & Glutes',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Back Squat',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Hip Thrust',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Leg Extension',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Leg Curl',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 7, subtitle: 'Rest', isRestDay: true),
    ],
  );

  static const RoutineTemplate upperLower = RoutineTemplate(
    id: 'upper_lower',
    name: 'Upper / Lower',
    description: '4-day balanced strength and hypertrophy split.',
    days: [
      RoutineTemplateDay(
        weekday: 1,
        subtitle: 'Upper A',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bench Press',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bent-over Row',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Overhead Barbell Press (Military Press)',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Wide Grip)',
            sets: 3,
            reps: 10,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 2,
        subtitle: 'Lower A',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Back Squat',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Romanian Deadlift',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(exerciseName: 'Leg Press', sets: 3, reps: 12),
          RoutineTemplateExercise(
            exerciseName: 'Standing Calf Raise Machine',
            sets: 4,
            reps: 15,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 3, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(
        weekday: 4,
        subtitle: 'Upper B',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Press',
            sets: 4,
            reps: 10,
          ),
          RoutineTemplateExercise(exerciseName: 'Pull-Up', sets: 3, reps: 8),
          RoutineTemplateExercise(
            exerciseName: 'Dumbbell Lateral Raise',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Hammer Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Triceps Pushdown (Straight Bar)',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 5,
        subtitle: 'Lower B',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Deadlift',
            sets: 4,
            reps: 6,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Bulgarian Split Squat',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Leg Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(exerciseName: 'Plank', sets: 3, reps: 60),
        ],
      ),
      RoutineTemplateDay(
        weekday: 6,
        subtitle: 'Cardio & Core',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Treadmill Run / Walk',
            sets: 1,
            reps: 25,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Hanging Leg Raise',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 7, subtitle: 'Rest', isRestDay: true),
    ],
  );

  static const RoutineTemplate broSplit = RoutineTemplate(
    id: 'bro_split',
    name: 'Bro split',
    description: 'Classic 5-day muscle-group focus.',
    days: [
      RoutineTemplateDay(
        weekday: 1,
        subtitle: 'Chest',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bench Press',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Press',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(exerciseName: 'Cable Fly (Mid)', sets: 3, reps: 12),
          RoutineTemplateExercise(exerciseName: 'Push-Up', sets: 3, reps: 15),
        ],
      ),
      RoutineTemplateDay(
        weekday: 2,
        subtitle: 'Back',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Deadlift',
            sets: 4,
            reps: 6,
          ),
          RoutineTemplateExercise(exerciseName: 'Pull-Up', sets: 3, reps: 8),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bent-over Row',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Wide Grip)',
            sets: 3,
            reps: 10,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 3,
        subtitle: 'Shoulders',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Overhead Barbell Press (Military Press)',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Dumbbell Lateral Raise',
            sets: 4,
            reps: 12,
          ),
          RoutineTemplateExercise(exerciseName: 'Face Pull', sets: 3, reps: 15),
        ],
      ),
      RoutineTemplateDay(
        weekday: 4,
        subtitle: 'Arms',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Curl',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Hammer Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Triceps Pushdown (Straight Bar)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Skull Crusher (EZ-Bar)',
            sets: 3,
            reps: 10,
          ),
        ],
      ),
      RoutineTemplateDay(
        weekday: 5,
        subtitle: 'Legs',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Back Squat',
            sets: 4,
            reps: 8,
          ),
          RoutineTemplateExercise(exerciseName: 'Leg Press', sets: 3, reps: 12),
          RoutineTemplateExercise(
            exerciseName: 'Leg Extension',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Leg Curl',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 6, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(weekday: 7, subtitle: 'Rest', isRestDay: true),
    ],
  );

  static const RoutineTemplate fullBody3Day = RoutineTemplate(
    id: 'full_body_3',
    name: 'Full body 3-day',
    description: 'Mon / Wed / Fri compound-focused full-body workouts.',
    days: [
      RoutineTemplateDay(
        weekday: 1,
        subtitle: 'Full Body A',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Barbell Back Squat',
            sets: 3,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bench Press',
            sets: 3,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Barbell Bent-over Row',
            sets: 3,
            reps: 8,
          ),
          RoutineTemplateExercise(exerciseName: 'Plank', sets: 3, reps: 60),
        ],
      ),
      RoutineTemplateDay(weekday: 2, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(
        weekday: 3,
        subtitle: 'Full Body B',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Deadlift',
            sets: 3,
            reps: 6,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Overhead Barbell Press (Military Press)',
            sets: 3,
            reps: 8,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Wide Grip)',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Hammer Curl',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 4, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(
        weekday: 5,
        subtitle: 'Full Body C',
        exercises: [
          RoutineTemplateExercise(exerciseName: 'Leg Press', sets: 3, reps: 10),
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Press',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Cable Row',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Kettlebell Swing',
            sets: 3,
            reps: 15,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 6, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(weekday: 7, subtitle: 'Rest', isRestDay: true),
    ],
  );

  static const RoutineTemplate beginner = RoutineTemplate(
    id: 'beginner',
    name: 'Beginner',
    description: 'Accessible 3-day starter routine with machine & bodyweight.',
    days: [
      RoutineTemplateDay(
        weekday: 1,
        subtitle: 'Starter A',
        exercises: [
          RoutineTemplateExercise(exerciseName: 'Leg Press', sets: 3, reps: 10),
          RoutineTemplateExercise(exerciseName: 'Push-Up', sets: 3, reps: 10),
          RoutineTemplateExercise(
            exerciseName: 'Lat Pulldown (Wide Grip)',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(exerciseName: 'Plank', sets: 3, reps: 45),
        ],
      ),
      RoutineTemplateDay(weekday: 2, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(
        weekday: 3,
        subtitle: 'Starter B',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Leg Extension',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Leg Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Seated Cable Row',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Dumbbell Lateral Raise',
            sets: 3,
            reps: 12,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 4, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(
        weekday: 5,
        subtitle: 'Starter C',
        exercises: [
          RoutineTemplateExercise(
            exerciseName: 'Incline Dumbbell Press',
            sets: 3,
            reps: 10,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Hammer Curl',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Triceps Pushdown (Straight Bar)',
            sets: 3,
            reps: 12,
          ),
          RoutineTemplateExercise(
            exerciseName: 'Treadmill Run / Walk',
            sets: 1,
            reps: 20,
          ),
        ],
      ),
      RoutineTemplateDay(weekday: 6, subtitle: 'Rest', isRestDay: true),
      RoutineTemplateDay(weekday: 7, subtitle: 'Rest', isRestDay: true),
    ],
  );
}
