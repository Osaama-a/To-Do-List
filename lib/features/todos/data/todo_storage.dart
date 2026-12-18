import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

class TodoStorage {
  static const _storageKey = 'saved_todos';

  Future<List<Todo>> loadTodos() async {
    final preferences = await SharedPreferences.getInstance();
    final rawData = preferences.getString(_storageKey);
    if (rawData == null || rawData.isEmpty) return [];

    try {
      final decoded = jsonDecode(rawData) as List<dynamic>;
      return decoded
          .map((item) => Todo.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // If locally stored data is invalid, start with an empty list.
      return [];
    }
  }

  Future<void> saveTodos(List<Todo> todos) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(todos.map((todo) => todo.toJson()).toList());
    await preferences.setString(_storageKey, encoded);
  }
}
