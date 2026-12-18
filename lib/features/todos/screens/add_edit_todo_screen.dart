import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/todo_list_notifier.dart';

class AddEditTodoScreen extends ConsumerStatefulWidget {
  const AddEditTodoScreen({super.key, this.todoId});

  final String? todoId;

  @override
  ConsumerState<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends ConsumerState<AddEditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todosAsync = ref.watch(todoListProvider);

    return todosAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Scaffold(body: Center(child: Text('Error: $error'))),
      data: (todos) {
        final matchingTodos = widget.todoId == null
            ? <dynamic>[]
            : todos.where((todo) => todo.id == widget.todoId).toList();
        final existing = matchingTodos.isEmpty ? null : matchingTodos.first;

        if (widget.todoId != null && existing == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task not found')),
            body: const Center(child: Text('This task no longer exists.')),
          );
        }

        if (!_initialized) {
          _titleController.text = existing?.title ?? '';
          _descriptionController.text = existing?.description ?? '';
          _initialized = true;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(existing == null ? 'Add task' : 'Edit task',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text('Task title',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Enter task title',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text('Description (optional)',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 5,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      hintText: 'Add more details about this task...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) return;
                            setState(() => _saving = true);
                            final notifier =
                                ref.read(todoListProvider.notifier);
                            if (existing == null) {
                              await notifier.addTodo(
                                title: _titleController.text,
                                description: _descriptionController.text,
                              );
                            } else {
                              await notifier.updateTodo(
                                id: existing.id,
                                title: _titleController.text,
                                description: _descriptionController.text,
                              );
                            }
                            if (mounted) context.pop();
                          },
                    icon: const Icon(Icons.save_outlined),
                    label: Text(existing == null ? 'Save task' : 'Update task'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
