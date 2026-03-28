import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import 'todo_provider.dart';
import '../domain/todo_model.dart';
import 'todo_form_screen.dart';
import '../../../shared/widgets/offline_banner.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TodoProvider>().loadTodos());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TodoProvider, AuthProvider>(
      builder: (context, todos, auth, child) {
        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            title: const Text('Task Manager'),
            actions: [
              // Статистика
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade700,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        size: 14, color: Colors.greenAccent),
                    const SizedBox(width: 4),
                    Text('${todos.completedCount}',
                        style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 8),
                    const Icon(Icons.radio_button_unchecked,
                        size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text('${todos.activeCount}',
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Вийти',
                onPressed: () => _confirmLogout(context, auth),
              ),
            ],
          ),
          body: Column(
            children: [
              if (todos.isOffline) const OfflineBanner(),
              // Пошук
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Пошук задач...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: todos.setSearch,
                ),
              ),
              // Фільтри
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    _chip(todos, TodoFilter.all, 'Всі'),
                    const SizedBox(width: 8),
                    _chip(todos, TodoFilter.active, 'Активні'),
                    const SizedBox(width: 8),
                    _chip(todos, TodoFilter.completed, 'Виконані'),
                  ],
                ),
              ),
              // Помилка
              if (todos.errorMessage != null && !todos.isOffline)
                Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(todos.errorMessage!,
                      style: const TextStyle(color: Colors.red)),
                ),
              // Список
              Expanded(
                child: todos.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : todos.filteredTodos.isEmpty
                        ? const Center(
                            child: Text('Задач не знайдено',
                                style: TextStyle(color: Colors.grey)))
                        : RefreshIndicator(
                            onRefresh: todos.loadTodos,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(8),
                              itemCount: todos.filteredTodos.length,
                              itemBuilder: (ctx, i) =>
                                  _todoCard(ctx, todos.filteredTodos[i], todos),
                            ),
                          ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TodoFormScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Нова задача'),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        );
      },
    );
  }

  Widget _chip(TodoProvider todos, TodoFilter f, String label) {
    final selected = todos.filter == f;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: Colors.blue,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (_) => todos.setFilter(f),
    );
  }

  Widget _todoCard(BuildContext context, TodoModel todo, TodoProvider todos) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Checkbox(
          value: todo.completed,
          activeColor: Colors.blue,
          onChanged: (_) => todos.toggleTodo(todo),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
            color: todo.completed ? Colors.grey : Colors.black87,
          ),
        ),
        subtitle: Text('Користувач #${todo.userId}',
            style: const TextStyle(fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TodoFormScreen(todo: todo)),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _confirmDelete(context, todo, todos),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, TodoModel todo, TodoProvider todos) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити задачу?'),
        content: Text(
          todo.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              todos.deleteTodo(todo.id);
            },
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Вийти з акаунту?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
  }
}
