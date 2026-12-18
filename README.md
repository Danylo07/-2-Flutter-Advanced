# Flutter Advanced — Модульний контроль 2

Навчальний проєкт з дисципліни **«Програмування для мобільних платформ»**
(змістовий модуль 2, теми 9–12): локальне сховище, файли, мережа, тестування.

Застосунок складається з головного меню та трьох екранів; четверте завдання — набір тестів.

## Можливості

- **Історія пошуку** — зберігається між запусками, без порожніх записів і дублікатів, максимум 10.
- **Нотатки** — JSON-файл у директорії документів; стійкість до відсутнього та пошкодженого файлу.
- **Користувачі з API** — завантаження з `jsonplaceholder.typicode.com`, таймаут 5 с, офлайн-режим із кешу.
- **Тести** — unit, widget, репозиторії з `MockClient`.

## Стек

| Технологія | Призначення |
|-----------|-------------|
| Flutter / Dart 3 | UI та логіка |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | історія пошуку, кеш користувачів |
| [`path_provider`](https://pub.dev/packages/path_provider) | директорія документів |
| [`http`](https://pub.dev/packages/http) | мережеві запити та `MockClient` у тестах |
| `flutter_test` | unit- та widget-тести |
| GitHub Actions | `flutter analyze` + `flutter test` |

## Структура

```
lib/
  main.dart
  task1_search_history/   сервіс + екран
  task2_notes/            модель, репозиторій, екран
  task3_users/            модель, репозиторій, екран
  task4_tests/            клас Cart
test/                     усі тести
docs/                     архітектура, відповідність вимогам, план відео
.github/workflows/        CI
```

Докладніше: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) · [`docs/TASKS.md`](docs/TASKS.md) · [`docs/VIDEO_SCRIPT.md`](docs/VIDEO_SCRIPT.md).

## Запуск

Репозиторій містить лише код. Платформні папки генеруються один раз:

```bash
flutter create . --project-name flutter_advanced_mc2
git checkout -- lib test   # якщо flutter create змінив lib/main.dart або test/
flutter pub get
flutter run
```

> Якщо репозиторій не під git, просто переконайтеся, що `lib/main.dart` не замінено
> шаблонним, а `test/widget_test.dart` — наш.

## Тести

```bash
flutter analyze
flutter test
```

| Файл | Що перевіряє |
|------|--------------|
| `cart_test.dart` | `Cart`: додавання, сумування, видалення, `ArgumentError` |
| `search_history_screen_test.dart` | сервіс історії; widget-тест: запит з'являється в списку |
| `notes_repository_test.dart` | відсутній файл, create/update, delete, пошкоджений JSON |
| `user_repository_test.dart` | `MockClient`: 200, 500, 500 + кеш, таймаут |
| `users_screen_test.dart` | стани екрана: дані, порожній, помилка + повтор, офлайн-банер |
| `models_test.dart` | `Note` та `User` (`fromJson`/`toJson`) |
| `widget_test.dart` | головний екран |

## Крайні випадки

| Ситуація | Поведінка |
|----------|-----------|
| Порожній / пробільний запит | ігнорується |
| Повторний запит («Flutter» / «flutter») | піднімається вгору, дубль не створюється |
| 11-й запит | найстаріший видаляється |
| Файл нотаток відсутній | порожній список |
| Файл нотаток пошкоджено | `NotesStorageException`, файл не перезаписується |
| Таймаут / код ≠ 200 / немає мережі | кеш, якщо є; інакше помилка з «Повторити» |
| `qty <= 0` у `Cart.add` | `ArgumentError` |

## Скріншоти

Додайте власні скріншоти екранів у `docs/screenshots/` та посилання на них тут.

## Відео

Запис екрану: _додайте посилання_.

## Використання ШІ

Код і документацію підготовлено за допомогою Claude (Anthropic); автор перевіряв і запускав
код самостійно. Повна декларація — у файлі звіту.

## Ліцензія

MIT — див. [`LICENSE`](LICENSE).
