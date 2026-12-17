# Ultimate Workout Tracker (Gym Tracker)

An offline-first Flutter Material 3 gym workout logger using **BLoC/Cubit**, **MVVM + Repository + DAO**, **GetIt** dependency injection, and **SQLite** (`gym_tracker.db`, schema v4).

## Project Overview

- **Architecture:** `View (Widget) -> Bloc/Cubit -> Repository -> DAO -> SQLite / SharedPreferences`
- **Core Stack:** Flutter, Material 3, `flutter_bloc`, `sqflite`, `get_it`, `equatable`, `intl`, `fl_chart`, `shared_preferences`, `archive`, `csv`, `file_picker`, `share_plus`
- **Features & Routes:**
  - **Home (`/`)** — Live workout timer, sequential set-by-set logging, extra set add/remove, Category → Exercise picker for adding extra exercises today (with remove option), stop-workout confirmation with today's report, and a 10-second all-done prompt.
  - **Manage Routines (`/routines`)** — Weekly Mon–Sun split planner, day subtitles, rest-day toggle, category-grouped reorderable lists, 3-step add exercise sheet, copy day, clear day, and routine templates (`Default 6-Day Split`, `Push / Pull / Legs`, `Upper / Lower`, `Bro split`, `Full body 3-day`, `Beginner`).
  - **Categories (`/categories`)** — Expandable browse-only view of all 12 muscle/activity categories with live exercise counts.
  - **All Exercises (`/exercises`)** — Searchable master library of all 260 built-in exercises + custom exercises, detail stats, PR tracking, progress charts, and create/edit/archive forms.
  - **History (`/history`)** — List and calendar views, filters, streaks, session day detail/editing, and per-exercise progress timelines.
  - **My Body (`/body` / `/my-body`)** — Body measurement logging, WHO/Asian BMI, body composition calculations, left/right balance analysis, trend charts, and entry comparison.
  - **Settings & Data Management (`/settings`, `/settings/data`)** — Dark / Hariyali themes, units (`kg/lb`, `km/mi`, `cm/in`), default rest timer, wakelock/auto-start preferences, full CSV+ZIP backup export/import, and double-confirmed data reset.

### Default Weekly Split (Pre-seeded)

| Day | Focus | Exercises |
| :--- | :--- | :--- |
| **Monday** | Legs + Abs | Barbell Back Squat, Leg Press, Leg Extension, Seated Leg Curl, Hanging Leg Raise, Plank |
| **Tuesday** | Chest, Triceps & Shoulders | Barbell Bench Press, Incline Dumbbell Press, Pec Deck (Machine Fly), Overhead Barbell Press (Military Press), Dumbbell Lateral Raise, Triceps Pushdown (Rope), Overhead Cable Extension (Rope) |
| **Wednesday** | Back & Biceps | Lat Pulldown (Wide Grip), Barbell Bent-over Row, Seated Cable Row, Straight-arm Pulldown, Barbell Curl, Hammer Curl |
| **Thursday** | Legs + Abs | Romanian Deadlift, Bulgarian Split Squat, Lying Leg Curl, Barbell Hip Thrust, Cable Crunch, Bicycle Crunch |
| **Friday** | Chest, Triceps & Shoulders | Incline Barbell Bench Press, Flat Dumbbell Press, Cable Fly (Mid), Seated Dumbbell Shoulder Press, Cable Lateral Raise, Skull Crusher (EZ-Bar), Triceps Pushdown (Straight Bar) |
| **Saturday** | Cardio, Back & Biceps | Treadmill Run / Walk, Rowing Machine, Pull-up, One-arm Dumbbell Row, Lat Pulldown (Close Grip), EZ-Bar Curl, Incline Dumbbell Curl |
| **Sunday** | Rest | Rest Day |

---

## Complete Built-in Exercise Library (12 Categories · 260 Exercises)

| # | Category | Count |
| :-: | :--- | :-: |
| 1 | [Chest](#1-chest-27) | 27 |
| 2 | [Back](#2-back-27) | 27 |
| 3 | [Shoulders](#3-shoulders-24) | 24 |
| 4 | [Biceps](#4-biceps-19) | 19 |
| 5 | [Triceps](#5-triceps-19) | 19 |
| 6 | [Forearms](#6-forearms-11) | 11 |
| 7 | [Legs](#7-legs-36) | 36 |
| 8 | [Calves](#8-calves-8) | 8 |
| 9 | [Abs / Core](#9-abs--core-27) | 27 |
| 10 | [Cardio](#10-cardio-19) | 19 |
| 11 | [Full Body / Functional](#11-full-body--functional-22) | 22 |
| 12 | [Stretching / Mobility](#12-stretching--mobility-21) | 21 |
| | **Total** | **260** |

---

### 1. Chest (27)

1. Barbell Bench Press
2. Incline Barbell Bench Press
3. Decline Barbell Bench Press
4. Flat Dumbbell Press
5. Incline Dumbbell Press
6. Decline Dumbbell Press
7. Flat Dumbbell Fly
8. Incline Dumbbell Fly
9. Dumbbell Pullover
10. Smith Machine Bench Press
11. Smith Machine Incline Press
12. Chest Press Machine
13. Incline Chest Press Machine
14. Pec Deck (Machine Fly)
15. Cable Crossover (High to Low)
16. Cable Crossover (Low to High)
17. Cable Fly (Mid)
18. Single-arm Cable Press
19. Landmine Press
20. Svend Press
21. Push-up
22. Incline Push-up
23. Decline Push-up
24. Wide Push-up
25. Diamond Push-up
26. Chest Dips
27. Weighted Chest Dips

### 2. Back (27)

1. Deadlift
2. Rack Pull
3. Pull-up
4. Chin-up
5. Neutral-grip Pull-up
6. Weighted Pull-up
7. Assisted Pull-up Machine
8. Lat Pulldown (Wide Grip)
9. Lat Pulldown (Close Grip)
10. Reverse-grip Lat Pulldown
11. Single-arm Lat Pulldown
12. Straight-arm Pulldown
13. Barbell Bent-over Row
14. Pendlay Row
15. One-arm Dumbbell Row
16. Chest-supported Dumbbell Row
17. Seated Cable Row
18. Wide-grip Seated Cable Row
19. T-Bar Row
20. Seated Row Machine
21. Smith Machine Row
22. Inverted Row
23. Back Extension (Hyperextension)
24. Good Morning
25. Barbell Shrug
26. Dumbbell Shrug
27. Superman Hold

### 3. Shoulders (24)

1. Overhead Barbell Press (Military Press)
2. Seated Barbell Shoulder Press
3. Push Press
4. Seated Dumbbell Shoulder Press
5. Standing Dumbbell Shoulder Press
6. Arnold Press
7. Smith Machine Shoulder Press
8. Shoulder Press Machine
9. Dumbbell Lateral Raise
10. Cable Lateral Raise
11. Lateral Raise Machine
12. Lean-away Lateral Raise
13. Dumbbell Front Raise
14. Plate Front Raise
15. Cable Front Raise
16. Rear Delt Fly (Dumbbell)
17. Reverse Pec Deck
18. Cable Rear Delt Fly
19. Face Pull
20. Upright Row (Barbell)
21. Cable Upright Row
22. Pike Push-up
23. Band Pull-apart
24. External Rotation (Cable)

### 4. Biceps (19)

1. Barbell Curl
2. EZ-Bar Curl
3. Dumbbell Curl
4. Alternating Dumbbell Curl
5. Hammer Curl
6. Cross-body Hammer Curl
7. Incline Dumbbell Curl
8. Preacher Curl (EZ-Bar)
9. Preacher Curl Machine
10. Dumbbell Preacher Curl
11. Concentration Curl
12. Spider Curl
13. Zottman Curl
14. Cable Curl (Straight Bar)
15. Rope Hammer Curl
16. Bayesian Cable Curl
17. High Cable Curl
18. Drag Curl
19. 21s (Barbell Curl)

### 5. Triceps (19)

1. Close-grip Bench Press
2. Triceps Pushdown (Rope)
3. Triceps Pushdown (Straight Bar)
4. Triceps Pushdown (V-Bar)
5. Reverse-grip Pushdown
6. Single-arm Cable Pushdown
7. Overhead Cable Extension (Rope)
8. Skull Crusher (EZ-Bar)
9. Dumbbell Skull Crusher
10. Overhead Dumbbell Extension
11. Single-arm Overhead Extension
12. Dumbbell Kickback
13. Cable Kickback
14. JM Press
15. Triceps Extension Machine
16. Triceps Dips
17. Assisted Dip Machine
18. Bench Dips
19. Close-grip Push-up

### 6. Forearms (11)

1. Barbell Wrist Curl
2. Dumbbell Wrist Curl
3. Reverse Wrist Curl
4. Behind-the-back Wrist Curl
5. Reverse Barbell Curl
6. Reverse Cable Curl
7. Wrist Roller
8. Plate Pinch
9. Dead Hang
10. Farmer's Walk
11. Gripper Squeeze

### 7. Legs (36)

1. Barbell Back Squat
2. Front Squat
3. Smith Machine Squat
4. Hack Squat
5. Pendulum Squat
6. Goblet Squat
7. Sumo Squat (Dumbbell)
8. Box Squat
9. Leg Press
10. Single-leg Leg Press
11. Leg Extension
12. Sissy Squat
13. Bodyweight Squat
14. Walking Lunges
15. Reverse Lunge
16. Barbell Lunge
17. Bulgarian Split Squat
18. Step-up
19. Romanian Deadlift
20. Dumbbell Romanian Deadlift
21. Single-leg Romanian Deadlift
22. Stiff-leg Deadlift
23. Sumo Deadlift
24. Lying Leg Curl
25. Seated Leg Curl
26. Standing Leg Curl
27. Nordic Hamstring Curl
28. Barbell Hip Thrust
29. Hip Thrust Machine
30. Glute Bridge
31. Cable Glute Kickback
32. Glute Kickback Machine
33. Hip Abduction Machine
34. Hip Adduction Machine
35. Cable Pull-through
36. Wall Sit

### 8. Calves (8)

1. Standing Calf Raise Machine
2. Seated Calf Raise
3. Leg Press Calf Raise
4. Smith Machine Calf Raise
5. Dumbbell Calf Raise
6. Single-leg Calf Raise
7. Donkey Calf Raise
8. Tibialis Raise

### 9. Abs / Core (27)

1. Crunches
2. Bicycle Crunch
3. Reverse Crunch
4. Decline Sit-up
5. Weighted Decline Sit-up
6. Cable Crunch
7. Ab Crunch Machine
8. Hanging Leg Raise
9. Hanging Knee Raise
10. Captain's Chair Leg Raise
11. Lying Leg Raise
12. Flutter Kicks
13. V-up
14. Toe Touch Crunch
15. Russian Twist
16. Cable Woodchopper
17. Pallof Press
18. Dumbbell Side Bend
19. Heel Touches
20. Ab Wheel Rollout
21. Dead Bug
22. Bird Dog
23. Plank
24. Side Plank
25. Hollow Body Hold
26. L-sit Hold
27. Mountain Climbers

### 10. Cardio (19)

1. Treadmill Run / Walk
2. Incline Treadmill Walk
3. Treadmill Interval Sprints
4. Elliptical (Cross Trainer)
5. Stair Climber / Step Mill
6. Stationary Cycling (Upright)
7. Recumbent Bike
8. Spin Bike
9. Air Bike (Assault Bike)
10. Rowing Machine
11. Ski Erg
12. Skipping Rope
13. Jumping Jacks
14. High Knees
15. HIIT Intervals
16. Outdoor Running
17. Outdoor Walking
18. Outdoor Cycling
19. Swimming

### 11. Full Body / Functional (22)

1. Burpees
2. Kettlebell Swing
3. Kettlebell Goblet Squat
4. Kettlebell Clean and Press
5. Turkish Get-up
6. Clean and Press
7. Power Clean
8. Hang Clean
9. Snatch
10. Thruster
11. Dumbbell Thruster
12. Dumbbell Snatch
13. Man Maker
14. Wall Ball
15. Medicine Ball Slam
16. Box Jump
17. Jump Squat
18. Bear Crawl
19. Battle Ropes
20. Sled Push
21. Sled Pull
22. Tire Flip

### 12. Stretching / Mobility (21)

1. Dynamic Warm-up
2. Foam Rolling
3. Hamstring Stretch
4. Quad Stretch
5. Hip Flexor Stretch
6. Pigeon Stretch
7. Butterfly Stretch
8. Calf Stretch
9. Chest Doorway Stretch
10. Cross-body Shoulder Stretch
11. Overhead Triceps Stretch
12. Lat Stretch
13. Child's Pose
14. Cobra Stretch
15. Seated Spinal Twist
16. Cat-Cow
17. World's Greatest Stretch
18. Arm Circles
19. Leg Swings
20. Shoulder Dislocates (Band)
21. Deep Squat Hold
