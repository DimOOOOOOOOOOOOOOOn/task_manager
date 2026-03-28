# 📋 Task Manager — Flutter App

> Практична робота 11 (Частина 3) — Комплексний мережевий Flutter додаток  
> Дисципліна: Програмування для мобільних платформ

---

## 📱 Опис проєкту

Task Manager — повноцінний Flutter додаток для управління задачами з авторизацією, offline режимом та інтеграцією REST API.

### ✨ Функціональність

- 🔐 **Авторизація** — вхід та реєстрація з збереженням токену
- ✅ **CRUD задачі** — створення, перегляд, редагування, видалення
- 🔍 **Фільтрація** — Всі / Активні / Виконані
- 🔎 **Пошук** — пошук задач по назві в реальному часі
- 📊 **Статистика** — кількість виконаних та активних задач
- 📶 **Offline режим** — кешування даних через Hive
- 🟠 **Індикатор офлайн** — банер при відсутності мережі

---

## 🛠 Технічний стек

| Технологія | Призначення |
|---|---|
| `dio` | HTTP клієнт з interceptors |
| `flutter_secure_storage` | Безпечне зберігання JWT токену |
| `hive_flutter` | Локальне кешування API відповідей |
| `connectivity_plus` | Перевірка стану мережі |
| `provider` | State management |
| `pretty_dio_logger` | Логування мережевих запитів |

---

## 🏗 Архітектура проєкту

```
lib/
├── core/
│   ├── network/
│   │   ├── dio_client.dart          # Налаштування Dio
│   │   ├── api_endpoints.dart       # URL константи
│   │   └── interceptors/
│   │       └── auth_interceptor.dart # Auth + 401 обробка
│   ├── storage/
│   │   └── cache_service.dart       # Hive кеш + connectivity
│   └── error/
│       └── app_exception.dart       # Власний клас помилок
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── auth_repository.dart # Логіка авторизації
│   │   └── presentation/
│   │       ├── auth_provider.dart   # Auth state management
│   │       └── login_screen.dart    # Екран входу/реєстрації
│   └── todos/
│       ├── data/
│       │   └── todo_repository.dart # CRUD + кешування
│       ├── domain/
│       │   └── todo_model.dart      # Модель задачі
│       └── presentation/
│           ├── todo_provider.dart   # Todos state management
│           ├── todo_list_screen.dart # Головний екран
│           └── todo_form_screen.dart # Форма створення/редагування
├── shared/
│   └── widgets/
│       └── offline_banner.dart      # Банер офлайн режиму
└── main.dart                        # Точка входу + провайдери
```

---

## 🚀 Як запустити

### 1. Клонувати репозиторій
```bash
git clone https://github.com/YOUR_USERNAME/task_manager.git
cd task_manager
```

### 2. Встановити залежності
```bash
flutter pub get
```

### 3. Запустити додаток
```bash
flutter run
```

---

## 🔑 Тестові акаунти

| Email | Пароль |
|---|---|
| `test@test.com` | `123456` |
| `user@user.com` | `password` |
| `admin@admin.com` | `admin123` |

> Або зареєструй новий акаунт з будь-яким email та паролем від 6 символів

---

## 🌐 API

| API | Призначення |
|---|---|
| [JSONPlaceholder](https://jsonplaceholder.typicode.com) | CRUD операції з задачами (`/todos`) |
| Mock Auth | Локальна авторизація з secure storage |

---

## 📸 Скріншоти

| Екран входу | Список задач | Форма задачі |
|---|---|---|
| ![Login](screenshots/login.png) | ![Tasks](screenshots/tasks.png) | ![Form](screenshots/form.png) |

---

## ✅ Критерії оцінювання

| Критерій | Реалізація | Бали |
|---|---|---|
| CRUD інтеграція з REST API | `todo_repository.dart` — GET/POST/PUT/DELETE через JSONPlaceholder | 1.5 |
| JWT авторизація з interceptor | `auth_interceptor.dart` + `flutter_secure_storage` | 1.5 |
| Кешування + offline режим | `cache_service.dart` + Hive + `connectivity_plus` | 1.5 |
| Якість архітектури та код | Чітка структура `core/features/shared` + Provider | 1.5 |

---

## 👨‍💻 Автор

**Ім'я:** YOUR_NAME  
**Група:** YOUR_GROUP  
**Дисципліна:** Програмування для мобільних платформ
