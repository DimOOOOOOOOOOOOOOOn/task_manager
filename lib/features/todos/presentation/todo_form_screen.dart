import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../domain/todo_model.dart';
import 'todo_provider.dart';

class TodoFormScreen extends StatefulWidget {
  final TodoModel? todo;
  const TodoFormScreen({super.key, this.todo});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  late TextEditingController _titleController;
  bool _isCompleted = false;

  bool get isEditing => widget.todo != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
    _isCompleted = widget.todo?.completed ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Редагувати задачу' : 'Нова задача'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Назва задачі',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'Введіть назву...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              maxLines: 3,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            if (isEditing)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  title: const Text('Позначити як виконане'),
                  value: _isCompleted,
                  activeColor: Colors.blue,
                  onChanged: (val) => setState(() => _isCompleted = val),
                ),
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _save,
                child: Text(
                  isEditing ? 'Зберегти зміни' : 'Створити задачу',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введіть назву задачі')),
      );
      return;
    }

    final todos = context.read<TodoProvider>();

    if (isEditing) {
      todos.updateTodoTitle(widget.todo!, title);
      if (_isCompleted != widget.todo!.completed) {
        todos.toggleTodo(widget.todo!);
      }
    } else {
      todos.addTodo(title);
    }

    Navigator.pop(context);
  }
}
