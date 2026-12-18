import 'dart:convert';

import 'package:flutter_advanced_mc2/task3_users/user_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _usersJson = jsonEncode([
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

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('успішна відповідь 200 парситься у користувачів і кешується', () async {
    final client = MockClient((_) async => http.Response(_usersJson, 200));
    final repo = UserRepository(client, prefs);

    final result = await repo.fetchUsers();

    expect(result.fromCache, isFalse);
    expect(result.users.single.name, 'Leanne Graham');
    expect(result.users.single.address.city, 'Gwenborough');
    expect(prefs.getString(UserRepository.cacheKey), _usersJson);
  });

  test('статус 500 без кешу — UsersException', () async {
    final client = MockClient((_) async => http.Response('error', 500));
    final repo = UserRepository(client, prefs);

    expect(repo.fetchUsers(), throwsA(isA<UsersException>()));
  });

  test('статус 500 з кешем — повертається кеш', () async {
    await prefs.setString(UserRepository.cacheKey, _usersJson);
    final client = MockClient((_) async => http.Response('error', 500));
    final repo = UserRepository(client, prefs);

    final result = await repo.fetchUsers();

    expect(result.fromCache, isTrue);
    expect(result.users, hasLength(1));
  });

  test('таймаут без кешу — UsersException', () async {
    final client = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return http.Response(_usersJson, 200);
    });
    final repo = UserRepository(
      client,
      prefs,
      timeout: const Duration(milliseconds: 20),
    );

    expect(repo.fetchUsers(), throwsA(isA<UsersException>()));
  });
}
