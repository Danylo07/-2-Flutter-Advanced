import 'package:flutter_advanced_mc2/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('головний екран показує всі завдання', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(App(prefs: prefs));

    expect(find.text('Модульний контроль 2'), findsOneWidget);
    expect(find.textContaining('Завдання 1'), findsOneWidget);
    expect(find.textContaining('Завдання 2'), findsOneWidget);
    expect(find.textContaining('Завдання 3'), findsOneWidget);
    expect(find.textContaining('Завдання 4'), findsOneWidget);
  });
}
