import 'package:flutter_advanced_mc2/task2_notes/note.dart';
import 'package:flutter_advanced_mc2/task3_users/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Note', () {
    test('toJson/fromJson — круговий обмін', () {
      final note = Note(
        id: '1',
        title: 'Title',
        body: 'Body',
        updatedAt: DateTime.utc(2026, 1, 2, 3, 4, 5),
      );
      final restored = Note.fromJson(note.toJson());
      expect(restored.id, '1');
      expect(restored.title, 'Title');
      expect(restored.body, 'Body');
      expect(restored.updatedAt, note.updatedAt);
    });

    test('fromJson без id кидає FormatException', () {
      expect(
        () => Note.fromJson({'title': 'x', 'updatedAt': '2026-01-01T00:00:00'}),
        throwsFormatException,
      );
    });

    test('copyWith змінює лише передані поля', () {
      final note = Note(id: '1', title: 'A', body: 'B', updatedAt: DateTime(2026));
      final copy = note.copyWith(title: 'C');
      expect(copy.id, '1');
      expect(copy.title, 'C');
      expect(copy.body, 'B');
    });
  });

  group('User', () {
    test('fromJson читає вкладену адресу', () {
      final user = User.fromJson({
        'id': 7,
        'name': 'Kurtis Weissnat',
        'username': 'Elwyn.Skiles',
        'email': 'telly@melissa.tv',
        'phone': '210.067.6132',
        'address': {
          'street': 'Rex Trail',
          'suite': 'Suite 280',
          'city': 'Howemouth',
          'zipcode': '58804-1099',
        },
      });
      expect(user.id, 7);
      expect(user.address.city, 'Howemouth');
    });

    test('відсутня адреса — порожні рядки, без падіння', () {
      final user = User.fromJson({'id': 1, 'name': 'A'});
      expect(user.address.city, '');
      expect(user.email, '');
    });
  });
}
