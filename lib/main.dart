import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/data/app_database.dart';
import 'src/data/zikirmatik_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  await database.initialize();

  runApp(ZikirmatikApp(repository: ZikirmatikRepository(database)));
}
