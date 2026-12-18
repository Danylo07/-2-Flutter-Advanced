import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'user.dart';

class UsersException implements Exception {
  const UsersException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UsersResult {
  const UsersResult(this.users, {required this.fromCache});

  final List<User> users;

  /// true — мережі немає, показано останню успішну відповідь з кешу.
  final bool fromCache;
}

class UserRepository {
  UserRepository(
    this._client,
    this._prefs, {
    this.timeout = const Duration(seconds: 5),
  });

  static const cacheKey = 'users_cache';
  static final _url = Uri.https('jsonplaceholder.typicode.com', '/users');

  final http.Client _client;
  final SharedPreferences _prefs;
  final Duration timeout;

  /// Завантажує користувачів. У разі помилки мережі / таймауту / статусу ≠ 200
  /// повертає кеш (якщо він є), інакше кидає [UsersException].
  Future<UsersResult> fetchUsers() async {
    try {
      final response = await _client.get(_url).timeout(timeout);
      if (response.statusCode != 200) {
        throw UsersException('Сервер повернув код ${response.statusCode}');
      }
      final users = _parse(response.body);
      await _prefs.setString(cacheKey, response.body);
      return UsersResult(users, fromCache: false);
    } on Exception catch (e) {
      final cached = _prefs.getString(cacheKey);
      if (cached != null) {
        try {
          return UsersResult(_parse(cached), fromCache: true);
        } on Exception {
          // Кеш пошкоджено — повертаємо оригінальну помилку нижче.
        }
      }
      throw UsersException(_describe(e));
    }
  }

  List<User> _parse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! List) {
        throw const FormatException('Очікувався JSON-масив');
      }
      return decoded
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TypeError {
      throw const FormatException('Неправильна структура даних');
    }
  }

  String _describe(Exception e) {
    if (e is UsersException) return e.message;
    if (e is TimeoutException) return 'Сервер не відповів за ${timeout.inSeconds} с';
    if (e is FormatException) return 'Сервер надіслав некоректні дані';
    return 'Немає з’єднання з мережею';
  }
}
