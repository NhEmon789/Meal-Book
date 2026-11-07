import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/app.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets('five tabs switch', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MealManagerApp()));
    await tester.pumpAndSettle();

    expect(find.text('হোম'), findsWidgets);
    await tester.tap(find.text('মিল').last);
    await tester.pumpAndSettle();
    expect(find.text('মিল'), findsWidgets);
    await tester.tap(find.text('বাজার').last);
    await tester.pumpAndSettle();
    expect(find.text('বাজার'), findsWidgets);
  });
}
