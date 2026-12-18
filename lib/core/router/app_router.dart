import 'package:go_router/go_router.dart';

import '../../features/todos/screens/add_edit_todo_screen.dart';
import '../../features/todos/screens/home_screen.dart';
import '../../features/todos/screens/todo_details_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/add',
      builder: (context, state) => const AddEditTodoScreen(),
    ),
    GoRoute(
      path: '/todo/:id',
      builder: (context, state) =>
          TodoDetailsScreen(todoId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/edit/:id',
      builder: (context, state) =>
          AddEditTodoScreen(todoId: state.pathParameters['id']),
    ),
  ],
);
