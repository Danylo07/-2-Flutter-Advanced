import 'package:shared_preferences/shared_preferences.dart';

/// Історія пошуку на SharedPreferences.
///
/// Правила: порожні запити ігноруються, дублікати (без урахування регістру)
/// не створюються — повторний запит піднімається нагору, максимум [maxItems].
class SearchHistoryService {
  SearchHistoryService(this._prefs, {this.maxItems = 10});

  static const storageKey = 'search_history';

  final SharedPreferences _prefs;
  final int maxItems;

  /// Усі запити: найновіший — першим.
  List<String> getAll() =>
      List.unmodifiable(_prefs.getStringList(storageKey) ?? const <String>[]);

  Future<void> add(String query) async {
    final value = query.trim();
    if (value.isEmpty) return;

    final list = List<String>.of(getAll());
    list.removeWhere((e) => e.toLowerCase() == value.toLowerCase());
    list.insert(0, value);
    if (list.length > maxItems) {
      list.removeRange(maxItems, list.length);
    }
    await _prefs.setStringList(storageKey, list);
  }

  Future<void> remove(String query) async {
    final list = List<String>.of(getAll())..remove(query);
    await _prefs.setStringList(storageKey, list);
  }

  Future<void> clear() async {
    await _prefs.remove(storageKey);
  }
}
