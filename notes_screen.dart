import 'package:flutter/material.dart';

import 'note.dart';
import 'notes_repository.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.repository});

  final NotesRepository repository;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> _notes = const [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    try {
      final notes = await widget.repository.load();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _error = null;
        _loading = false;
      });
    } on NotesStorageException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _edit([Note? existing]) async {
    final title = TextEditingController(text: existing?.title);
    final body = TextEditingController(text: existing?.body);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Нова нотатка' : 'Редагування'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Заголовок')),
            TextField(controller: body, decoration: const InputDecoration(labelText: 'Текст'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Скасувати')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Зберегти')),
        ],
      ),
    );
    if (saved != true) return;

    final note = Note(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.text.trim(),
      body: body.text.trim(),
      updatedAt: DateTime.now(),
    );
    await _run(() => widget.repository.save(note));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on NotesStorageException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    } else if (_notes.isEmpty) {
      content = const Center(child: Text('Нотаток ще немає'));
    } else {
      content = ListView.builder(
        itemCount: _notes.length,
        itemBuilder: (context, i) {
          final n = _notes[i];
          return ListTile(
            title: Text(n.title.isEmpty ? '(без заголовка)' : n.title),
            subtitle: Text(n.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () => _edit(n),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _run(() => widget.repository.delete(n.id)),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Нотатки')),
      body: content,
      floatingActionButton: _error == null
          ? FloatingActionButton(onPressed: _edit, child: const Icon(Icons.add))
          : null,
    );
  }
}
