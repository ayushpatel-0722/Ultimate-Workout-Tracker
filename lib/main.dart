import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/app.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/database/database_init.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDatabaseFactory();
  await configureDependencies();
  // Ensure database & seed data initialize cleanly on all platforms (including Web).
  await getIt<AppDatabase>().database;
  await getIt<HistoryRepository>().getStreak();
  runApp(const GymTrackerApp());
}
