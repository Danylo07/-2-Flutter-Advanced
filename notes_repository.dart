import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'note.dart';

/// Зрозуміла помилка сховища нотаток (замість падіння застосунку).
class NotesStorageException implements Exception {
  const NotesStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

typedef DirectoryProvider = Future<Directory> Function();

/// Зберігає нотатки у JSON-файлі в директорії документів.
class NotesRepository {
  NotesRepository({DirectoryProvider? directoryProvider, this.fileName = 'notes.json'})
      : _directoryProvider = directoryProvider ?? getApplicationDocumentsDirectory;

  final DirectoryProvider _directoryProvider;
  final String fileName;

  Future<File> _file() async {
    final dir = await _directoryProvider();
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  /// Відсутній файл — порожній список. Пошкоджений JSON — [NotesStorageException].
  Future<List<Note>> load() async {
    final file = await _file();
    if (!await file.exists()) return [];

    final String raw;
    try {
      raw = await file.readAsString();
    } on FileSystemException catch (e) {
      throw NotesStorageException('Не вдалося прочитати файл нотаток: ${e.message}');
    }
    if (raw.trim().isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('Очікувався список нотаток');
      }
      final notes = decoded
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return notes;
    } on FormatException {
      throw const NotesStorageException(
          'Файл нотаток пошкоджено: некоректний JSON. Дані не змінено.');
    } on TypeError {
      throw const NotesStorageException(
          'Файл нотаток пошкоджено: неправильна структура даних. Дані не змінено.');
    }
  }

  /// Створює нотатку або оновлює наявну (за id).
  /// Якщо файл пошкоджений — кидає помилку і НЕ перезаписує його.
  Future<void> save(Note note) async {
    final notes = await load();
    final index = notes.indexWhere((n) => n.id == note.id);
    if (index >= 0) {
      notes[index] = note;
    } else {
      notes.add(note);
    }
    await _write(notes);
  }

  Future<void> delete(String id) async {
    final notes = await load();
    final before = notes.length;
    notes.removeWhere((n) => n.id == id);
    if (notes.length == before) return;
    await _write(notes);
  }

  Future<void> _write(List<Note> notes) async {
    final file = await _file();
    final tmp = File('${file.path}.tmp');
    try {
      await tmp.writeAsString(jsonEncode(notes.map((n) => n.toJson()).toList()),
          flush: true);
      await tmp.rename(file.path);
    } on FileSystemException catch (e) {
      throw NotesStorageException('Не вдалося зберегти нотатки: ${e.message}');
    }
  }
}
