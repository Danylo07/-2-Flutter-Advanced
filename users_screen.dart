import 'package:flutter/material.dart';

import 'user.dart';
import 'user_repository.dart';

enum _Status { loading, error, empty, data }

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key, required this.repository});

  final UserRepository repository;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  _Status _status = _Status.loading;
  List<User> _users = const [];
  bool _fromCache = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _status = _Status.loading);
    try {
      final result = await widget.repository.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = result.users;
        _fromCache = result.fromCache;
        _status = result.users.isEmpty ? _Status.empty : _Status.data;
      });
    } on UsersException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _status = _Status.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Користувачі')),
      body: switch (_status) {
        _Status.loading => const Center(child: CircularProgressIndicator()),
        _Status.error => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 8),
                Text(_error, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: _load, child: const Text('Повторити')),
              ],
            ),
          ),
        _Status.empty => const Center(child: Text('Список користувачів порожній')),
        _Status.data => Column(
            children: [
              if (_fromCache)
                MaterialBanner(
                  content: const Text('Офлайн-режим: показано збережені дані'),
                  leading: const Icon(Icons.cloud_off),
                  actions: [TextButton(onPressed: _load, child: const Text('Оновити'))],
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _users.length,
                    itemBuilder: (context, i) {
                      final u = _users[i];
                      return ListTile(
                        leading: CircleAvatar(child: Text('${u.id}')),
                        title: Text(u.name),
                        subtitle: Text('${u.email}\n${u.address.city}, ${u.address.street}'),
                        isThreeLine: true,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
      },
    );
  }
}
