import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/todo_list_notifier.dart';

class TodoDetailsScreen extends ConsumerWidget {
  const TodoDetailsScreen({super.key, required this.todoId});

  final String todoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todoListProvider);

    return todosAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Scaffold(body: Center(child: Text('Error: $error'))),
      data: (todos) {
        final matches = todos.where((todo) => todo.id == todoId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task details')),
            body: const Center(child: Text('Task not found.')),
          );
        }
        final todo = matches.first;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task details',
                style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                tooltip: 'Edit task',
                onPressed: () => context.push('/edit/$todoId'),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete task',
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Delete task?'),
                      content: const Text(
                          'Are you sure you want to delete this task?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await ref
                        .read(todoListProvider.notifier)
                        .deleteTodo(todoId);
                    if (context.mounted) context.pop();
                  }
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: todo.isCompleted
                        ? const Color(0xFFE2F5E9)
                        : const Color(0xFFE9ECFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    todo.isCompleted ? 'Completed' : 'In progress',
                    style: TextStyle(
                      color: todo.isCompleted
                          ? const Color(0xFF21864A)
                          : const Color(0xFF4358D5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  todo.title,
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
                const Text('Description',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  todo.description.isEmpty
                      ? 'No description provided.'
                      : todo.description,
                  style: const TextStyle(
                      fontSize: 16, height: 1.5, color: Colors.black87),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: todo.isCompleted,
                  title: const Text('Mark as completed'),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (_) => ref
                      .read(todoListProvider.notifier)
                      .toggleTodo(todoId),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
