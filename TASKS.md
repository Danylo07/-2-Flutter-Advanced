# Відповідність вимогам завдання

## Завдання 1 — Історія пошуку

| Вимога | Реалізація |
|--------|-----------|
| `add` — на початок | `list.insert(0, value)` |
| Порожні рядки ігноруються | `trim()` + `isEmpty` → `return` |
| Дублікати не створюються, повторний запит піднімається | `removeWhere` (без урахування регістру) перед вставкою |
| Не більше 10 | `removeRange(maxItems, length)` |
| `getAll`, `remove`, `clear` | `search_history_service.dart` |
| Список на екрані, зберігається після перезапуску | `SearchHistoryScreen` + `SharedPreferences` |

## Завдання 2 — Нотатки у файлі

| Вимога | Реалізація |
|--------|-----------|
| Модель `Note` з `toJson`/`fromJson` | `note.dart` (валідація структури) |
| `load`, `save` (створення й оновлення), `delete` | `notes_repository.dart` |
| Відсутній файл — порожній список | `if (!await file.exists()) return []` |
| Пошкоджений JSON — зрозуміла помилка без падіння | `NotesStorageException`, екран показує повідомлення |

## Завдання 3 — Мережа та офлайн-режим

| Вимога | Реалізація |
|--------|-----------|
| Модель `User` з вкладеною адресою | `user.dart` |
| Стани: завантаження, помилка + «Повторити», порожній, дані | `users_screen.dart` (`enum _Status`) |
| Таймаут 5 с, перевірка статус-коду | `.timeout(timeout)`, `statusCode != 200` |
| Кеш останньої успішної відповіді | `SharedPreferences`, банер «Офлайн-режим» |

## Завдання 4 — Тести

| Вимога | Файл |
|--------|------|
| ≥ 4 unit-тести `Cart`, у т. ч. помилка | `test/cart_test.dart` (7 тестів) |
| Widget-тест: запит з'являється в історії | `test/search_history_screen_test.dart` |
| Тест репозиторію з `MockClient`: успіх і 500 | `test/user_repository_test.dart` |

Додатково: `notes_repository_test.dart`, `models_test.dart`, `users_screen_test.dart`, `widget_test.dart`.
