import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_advanced_mc2/task3_users/user_repository.dart';
import 'package:flutter_advanced_mc2/task3_users/users_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _json = jsonEncode([
  {
    'id': 1,
    'name': 'Leanne Graham',
    'username': 'Bret',
    'email': 'sincere@april.biz',
    'phone': '1-770-736-8031',
    'address': {
      'street': 'Kulas Light',
      'suite': 'Apt. 556',
      'city': 'Gwenborough',
      'zipcode': '92998-3874',
    },
  },
]);

Future<Widget> _app(
  Future<http.Response> Function(http.Request) handler, {
  Map<String, Object> prefsValues = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  return MaterialApp(
    home: UsersScreen(repository: UserRepository(MockClient(handler), prefs)),
  );
}

void main() {
  testWidgets('показує індикатор, потім дані', (tester) async {
    await tester.pumpWidget(await _app((_) async => http.Response(_json, 200)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('порожній список', (tester) async {
    await tester.pumpWidget(await _app((_) async => http.Response('[]', 200)));
    await tester.pumpAndSettle();
    expect(find.text('Список користувачів порожній'), findsOneWidget);
  });

  testWidgets('помилка → «Повторити» → дані', (tester) async {
    var calls = 0;
    await tester.pumpWidget(await _app((_) async {
      calls++;
      return calls == 1 ? http.Response('error', 500) : http.Response(_json, 200);
    }));
    await tester.pumpAndSettle();

    expect(find.text('Повторити'), findsOneWidget);
    expect(find.text('Сервер повернув код 500'), findsOneWidget);

    await tester.tap(find.text('Повторити'));
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('без мережі показується кеш з банером офлайн-режиму', (tester) async {
    await tester.pumpWidget(await _app(
      (_) async => http.Response('error', 500),
      prefsValues: {UserRepository.cacheKey: _json},
    ));
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Офлайн-режим: показано збережені дані'), findsOneWidget);
  });
}
