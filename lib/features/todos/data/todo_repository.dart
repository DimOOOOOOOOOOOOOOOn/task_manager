import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/cache_service.dart';
import '../../../core/error/app_exception.dart';
import '../domain/todo_model.dart';

class TodoRepository {
  final Dio _dio = DioClient.createTodosDio();
  final CacheService _cache = CacheService();
  static const String _cacheKey = 'todos_cache';

  // ID більше цього числа — локально створені задачі
  // JSONPlaceholder має лише id від 1 до 200
  static const int _maxRemoteId = 200;

  static const List<String> _ukrainianTitles = [
    'Купити продукти в супермаркеті',
    'Зателефонувати лікарю',
    'Здати лабораторну роботу',
    'Прочитати розділ книги',
    'Зробити зарядку вранці',
    'Оплатити комунальні послуги',
    'Написати звіт по практиці',
    'Прибрати кімнату',
    'Вивчити нову тему з Flutter',
    'Приготувати вечерю',
    'Перевірити пошту',
    'Зустрітись з другом',
    'Записатись на курси',
    'Завершити проєкт',
    'Зробити резервну копію файлів',
    'Відповісти на повідомлення',
    'Скласти план на тиждень',
    'Переглянути нотатки',
    'Підготуватись до іспиту',
    'Відремонтувати велосипед',
  ];

  Future<List<TodoModel>> getTodos() async {
    if (await _cache.isOnline()) {
      try {
        final response = await _dio.get(
          '/todos',
          queryParameters: {'userId': 1, '_limit': 20},
        );
        final List data = response.data;
        await _cache.cache(_cacheKey, data);
        return data.asMap().entries.map((entry) {
          final json = Map<String, dynamic>.from(entry.value);
          if (entry.key < _ukrainianTitles.length) {
            json['title'] = _ukrainianTitles[entry.key];
          }
          return TodoModel.fromJson(json);
        }).toList();
      } on DioException catch (e) {
        throw AppException('Помилка завантаження: ${e.message}');
      }
    } else {
      final cached = _cache.getCached(_cacheKey);
      if (cached != null) {
        final List data = cached as List;
        return data.asMap().entries.map((entry) {
          final json = Map<String, dynamic>.from(entry.value as Map);
          if (entry.key < _ukrainianTitles.length) {
            json['title'] = _ukrainianTitles[entry.key];
          }
          return TodoModel.fromJson(json);
        }).toList();
      }
      throw AppException('Немає підключення та кешованих даних');
    }
  }

  Future<TodoModel> createTodo(String title) async {
    try {
      final response = await _dio.post('/todos', data: {
        'title': title,
        'completed': false,
        'userId': 1,
      });
      return TodoModel.fromJson(response.data);
    } on DioException catch (e) {
      throw AppException('Помилка створення: ${e.message}');
    }
  }

  Future<TodoModel> updateTodo(TodoModel todo) async {
    // Якщо це локально створена задача — не відправляємо на сервер
    // бо JSONPlaceholder не знає про неї (id > 200)
    if (todo.id > _maxRemoteId) {
      return todo; // просто повертаємо як є
    }

    try {
      final response = await _dio.put(
        '/todos/${todo.id}',
        data: todo.toJson(),
      );
      return TodoModel.fromJson(response.data);
    } on DioException catch (e) {
      throw AppException('Помилка оновлення: ${e.message}');
    }
  }

  Future<void> deleteTodo(int id) async {
    // Якщо локальна задача — не відправляємо на сервер
    if (id > _maxRemoteId) {
      return;
    }

    try {
      await _dio.delete('/todos/$id');
    } on DioException catch (e) {
      throw AppException('Помилка видалення: ${e.message}');
    }
  }
}
