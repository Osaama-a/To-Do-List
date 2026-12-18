import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/todo_storage.dart';
import '../models/todo.dart';

final todoStorageProvider = Provider<TodoStorage>((ref) => TodoStorage());

final todoListProvider =
    AsyncNotifierProvider<TodoListNotifier, List<Todo>>(TodoListNotifier.new);

class TodoListNotifier extends AsyncNotifier<List<Todo>> {
  TodoStorage get _storage => ref.read(todoStorageProvider);

  @override
  Future<List<Todo>> build() => _storage.loadTodos();

  Future<void> addTodo({
    required String title,
    required String description,
  }) async {
    final current = state.valueOrNull ?? [];
    final todo = Todo(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      description: description.trim(),
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    final updated = [todo, ...current];
    state = AsyncData(updated);
    await _storage.saveTodos(updated);
  }

  Future<void> updateTodo({
    required String id,
    required String title,
    required String description,
  }) async {
    final current = state.valueOrNull ?? [];
    final updated = current
        .map((todo) => todo.id == id
            ? todo.copyWith(
                title: title.trim(),
                description: description.trim(),
              )
            : todo)
        .toList();
    state = AsyncData(updated);
    await _storage.saveTodos(updated);
  }

  Future<void> toggleTodo(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current
        .map((todo) => todo.id == id
            ? todo.copyWith(isCompleted: !todo.isCompleted)
            : todo)
        .toList();
    state = AsyncData(updated);
    await _storage.saveTodos(updated);
  }

  Future<void> deleteTodo(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current.where((todo) => todo.id != id).toList();
    state = AsyncData(updated);
    await _storage.saveTodos(updated);
  }
}
