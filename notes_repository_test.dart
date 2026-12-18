import 'dart:io';

import 'package:flutter_advanced_mc2/task2_notes/note.dart';
import 'package:flutter_advanced_mc2/task2_notes/notes_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late NotesRepository repo;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('notes_test');
    repo = NotesRepository(directoryProvider: () async => dir);
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  Note note(String id, String title, {int minute = 0}) => Note(
        id: id,
        title: title,
        body: 'body',
        updatedAt: DateTime(2026, 1, 1, 12, minute),
      );

  test('відсутній файл — порожній список', () async {
    expect(await repo.load(), isEmpty);
  });

  test('save створює, а повторний save оновлює нотатку', () async {
    await repo.save(note('1', 'Перша'));
    await repo.save(note('1', 'Оновлена', minute: 5));

    final notes = await repo.load();
    expect(notes, hasLength(1));
    expect(notes.single.title, 'Оновлена');
  });

  test('delete видаляє нотатку за id', () async {
    await repo.save(note('1', 'A'));
    await repo.save(note('2', 'B', minute: 1));
    await repo.delete('1');

    final notes = await repo.load();
    expect(notes.map((n) => n.id), ['2']);
  });

  test('пошкоджений JSON — NotesStorageException і файл не змінюється', () async {
    final file = File('${dir.path}${Platform.pathSeparator}notes.json');
    await file.writeAsString('{ not json');

    expect(repo.load(), throwsA(isA<NotesStorageException>()));
    expect(repo.save(note('1', 'A')), throwsA(isA<NotesStorageException>()));
    expect(await file.readAsString(), '{ not json');
  });
}
