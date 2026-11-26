import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/providers/app_providers.dart';
import 'data/memory/demo_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final session = await createDemoSession();
  runApp(
    ProviderScope(
      overrides: [demoSessionProvider.overrideWithValue(session)],
      child: const MealManagerApp(),
    ),
  );
}
