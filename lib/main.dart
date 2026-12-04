import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/app_providers.dart';
import 'core/settings/settings_provider.dart';
import 'data/memory/demo_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // শুধু দরকারি দুটি ভাষা, সব ভাষা নয়
  await Future.wait([
    initializeDateFormatting('bn'),
    initializeDateFormatting('en'),
  ]);
  final prefs = await SharedPreferences.getInstance();
  final session = await createDemoSession();
  runApp(
    ProviderScope(
      overrides: [
        demoSessionProvider.overrideWithValue(session),
        sharedPrefsProvider.overrideWithValue(prefs),
      ],
      child: const MealManagerApp(),
    ),
  );
}
