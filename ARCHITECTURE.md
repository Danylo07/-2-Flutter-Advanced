# Архітектура

Кожне завдання — окремий модуль у `lib/` з чітким поділом на **дані** та **UI**.
Залежності (`SharedPreferences`, `http.Client`, директорія документів) передаються
через конструктор — завдяки цьому логіку можна тестувати без реальної мережі,
диска та пристрою.

```
lib/
├── main.dart                         # точка входу, головне меню
├── task1_search_history/
│   ├── search_history_service.dart   # логіка історії (SharedPreferences)
│   └── search_history_screen.dart    # UI: поле пошуку + список
├── task2_notes/
│   ├── note.dart                     # модель, toJson/fromJson
│   ├── notes_repository.dart         # JSON-файл у директорії документів
│   └── notes_screen.dart             # демо-UI
├── task3_users/
│   ├── user.dart                     # User + вкладена Address
│   ├── user_repository.dart          # http, таймаут, статус-код, кеш
│   └── users_screen.dart             # стани: loading/error/empty/data
└── task4_tests/
    └── cart.dart                     # клас Cart із завдання
```

## Потік даних

```
Екран ──▶ Сервіс / Репозиторій ──▶ SharedPreferences | File | http.Client
   ◀── результат або типізована помилка (UsersException, NotesStorageException)
```

- Екрани не знають, звідки беруться дані, і ловлять лише типізовані помилки.
- Репозиторії не кидають «сирі» винятки (`SocketException`, `FormatException`)
  назовні — вони перетворюються на зрозумілі повідомлення.

## Ключові рішення

| Рішення | Чому |
|---------|------|
| Передача `SharedPreferences` / `http.Client` у конструктор | Підстановка `setMockInitialValues` і `MockClient` у тестах |
| `DirectoryProvider` у `NotesRepository` | У тестах — тимчасова директорія замість `path_provider` |
| Запис нотаток через `.tmp` + `rename` | Збій під час запису не псує існуючий файл |
| `save` не перезаписує пошкоджений файл | Користувач не втрачає дані мовчки |
| Кеш = сирий JSON останньої успішної відповіді | Простота, відповідає вимозі «остання успішна відповідь» |
| Запит у `initState`, а не у `build` | Не повторюється при кожній перебудові віджета |
