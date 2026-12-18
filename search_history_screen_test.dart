import 'package:flutter/material.dart';
import 'package:flutter_advanced_mc2/task1_search_history/search_history_screen.dart';
import 'package:flutter_advanced_mc2/task1_search_history/search_history_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SearchHistoryService', () {
    late SearchHistoryService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = SearchHistoryService(await SharedPreferences.getInstance());
    });

    test('ігнорує порожні рядки', () async {
      await service.add('   ');
      expect(service.getAll(), isEmpty);
    });

    test('дублікат піднімається вгору без створення копії', () async {
      await service.add('a');
      await service.add('b');
      await service.add('a');
      expect(service.getAll(), ['a', 'b']);
    });

    test('зберігає не більше 10 запитів', () async {
      for (var i = 1; i <= 12; i++) {
        await service.add('q$i');
      }
      expect(service.getAll().length, 10);
      expect(service.getAll().first, 'q12');
    });

    test('remove та clear', () async {
      await service.add('a');
      await service.add('b');
      await service.remove('a');
      expect(service.getAll(), ['b']);
      await service.clear();
      expect(service.getAll(), isEmpty);
    });
  });

  testWidgets('введений запит з\'являється в історії', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = SearchHistoryService(prefs);

    await tester.pumpWidget(
      MaterialApp(home: SearchHistoryScreen(service: service)),
    );
    expect(find.text('Історія порожня'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search_field')), 'flutter');
    await tester.tap(find.byKey(const Key('search_button')));
    await tester.pumpAndSettle();

    // Поле очищується, тому текст «flutter» є лише в списку історії.
    expect(find.text('flutter'), findsOneWidget);
    expect(find.text('Історія порожня'), findsNothing);
  });
}
