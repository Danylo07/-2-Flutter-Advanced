import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'task1_search_history/search_history_screen.dart';
import 'task1_search_history/search_history_service.dart';
import 'task2_notes/notes_repository.dart';
import 'task2_notes/notes_screen.dart';
import 'task3_users/user_repository.dart';
import 'task3_users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(App(prefs: prefs));
}

class App extends StatelessWidget {
  const App({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Advanced — МК2',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: HomeScreen(prefs: prefs),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.prefs});

  final SharedPreferences prefs;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Модульний контроль 2')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Завдання 1 — Історія пошуку'),
            onTap: () => _open(
              context,
              SearchHistoryScreen(service: SearchHistoryService(prefs)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.note_alt_outlined),
            title: const Text('Завдання 2 — Нотатки у файлі'),
            onTap: () => _open(context, NotesScreen(repository: NotesRepository())),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Завдання 3 — Користувачі (мережа + кеш)'),
            onTap: () => _open(
              context,
              UsersScreen(repository: UserRepository(http.Client(), prefs)),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.science_outlined),
            title: Text('Завдання 4 — Тести'),
            subtitle: Text('Запустіть: flutter test'),
          ),
        ],
      ),
    );
  }
}
