import 'package:flutter/material.dart';
import '../data/todo_repository.dart';
import '../domain/todo_model.dart';

enum TodoFilter { all, active, completed }

class TodoProvider extends ChangeNotifier {
  final TodoRepository _repo = TodoRepository();

  List<TodoModel> _todos = [];
  TodoFilter filter = TodoFilter.all;
  String searchQuery = '';
  bool isLoading = false;
  String? errorMessage;
  bool isOffline = false;

  List<TodoModel> get filteredTodos {
    return _todos.where((todo) {
      final matchesFilter = filter == TodoFilter.all ||
          (filter == TodoFilter.active && !todo.completed) ||
          (filter == TodoFilter.completed && todo.completed);
      final matchesSearch = searchQuery.isEmpty ||
          todo.title.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
  }

  int get completedCount => _todos.where((t) => t.completed).length;
  int get activeCount => _todos.where((t) => !t.completed).length;

  Future<void> loadTodos() async {
    isLoading = true;
    errorMessage = null;
    isOffline = false;
    notifyListeners();
    try {
      _todos = await _repo.getTodos();
    } catch (e) {
      errorMessage = e.toString();
      isOffline = e.toString().contains('підключення');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTodo(String title) async {
    try {
      final newTodo = await _repo.createTodo(title);
      // JSONPlaceholder завжди повертає id=201,
      // тому генеруємо унікальний локально
      final localTodo = TodoModel(
        id: DateTime.now().millisecondsSinceEpoch,
        userId: 1,
        title: title,
        completed: false,
      );
      _todos.insert(0, localTodo);
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleTodo(TodoModel todo) async {
    todo.completed = !todo.completed;
    notifyListeners();
    try {
      await _repo.updateTodo(todo);
    } catch (e) {
      // Відкочуємо при помилці
      todo.completed = !todo.completed;
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateTodoTitle(TodoModel todo, String newTitle) async {
    final oldTitle = todo.title;
    todo.title = newTitle;
    notifyListeners();
    try {
      await _repo.updateTodo(todo);
    } catch (e) {
      todo.title = oldTitle;
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTodo(int id) async {
    final removed = _todos.firstWhere((t) => t.id == id);
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
    try {
      await _repo.deleteTodo(id);
    } catch (e) {
      // Відновлюємо якщо помилка
      _todos.add(removed);
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  void setFilter(TodoFilter newFilter) {
    filter = newFilter;
    notifyListeners();
  }

  void setSearch(String query) {
    searchQuery = query;
    notifyListeners();
  }
}
