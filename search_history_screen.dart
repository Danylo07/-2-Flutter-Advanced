import 'package:flutter/material.dart';

import 'search_history_service.dart';

class SearchHistoryScreen extends StatefulWidget {
  const SearchHistoryScreen({super.key, required this.service});

  final SearchHistoryService service;

  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  final _controller = TextEditingController();
  late List<String> _history;

  @override
  void initState() {
    super.initState();
    _history = widget.service.getAll();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _history = widget.service.getAll());

  Future<void> _submit([String? value]) async {
    await widget.service.add(value ?? _controller.text);
    _controller.clear();
    if (!mounted) return;
    _refresh();
  }

  Future<void> _remove(String query) async {
    await widget.service.remove(query);
    if (!mounted) return;
    _refresh();
  }

  Future<void> _clear() async {
    await widget.service.clear();
    if (!mounted) return;
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Історія пошуку'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              key: const Key('clear_button'),
              tooltip: 'Очистити історію',
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clear,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              key: const Key('search_field'),
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _submit,
              decoration: InputDecoration(
                hintText: 'Введіть запит',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  key: const Key('search_button'),
                  icon: const Icon(Icons.search),
                  onPressed: _submit,
                ),
              ),
            ),
          ),
          Expanded(
            child: _history.isEmpty
                ? const Center(child: Text('Історія порожня'))
                : ListView.builder(
                    itemCount: _history.length,
                    itemBuilder: (context, index) {
                      final query = _history[index];
                      return ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(query),
                        onTap: () => _submit(query),
                        trailing: IconButton(
                          tooltip: 'Видалити',
                          icon: const Icon(Icons.close),
                          onPressed: () => _remove(query),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
