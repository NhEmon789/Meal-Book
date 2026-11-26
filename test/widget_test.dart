import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/app.dart';
import 'package:mealmanagement/core/providers/app_providers.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets('five tabs switch', (tester) async {
    final session = await createDemoSession();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [demoSessionProvider.overrideWithValue(session)],
        child: const MealManagerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('হোম'), findsWidgets);
    await tester.tap(find.text('মিল').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাজার').last);
    await tester.pumpAndSettle();
    expect(find.text('বাজার'), findsWidgets);
  });
}
