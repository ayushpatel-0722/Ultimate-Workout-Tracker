import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/app.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/database/database_init.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDatabaseFactory();
  await configureDependencies();
  if (!kIsWeb) {
    // Ensure database & seed data initialize cleanly on native/desktop targets.
    await getIt<AppDatabase>().database;
  }
  runApp(const GymTrackerApp());
}
