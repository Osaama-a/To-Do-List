# To-Do List App — Flutter Assignment 1

A simple task manager built with Flutter, GoRouter, Riverpod, and SharedPreferences.

## Features
- Home screen lists all saved tasks.
- Create a task with a required title and optional description.
- New tasks appear at the top.
- Mark tasks complete/incomplete; completed titles are crossed out.
- Open a separate details screen.
- Edit and delete tasks.
- Tasks persist locally using SharedPreferences.

## Folder structure
```text
lib/
  main.dart
  app.dart
  core/
    router/
      app_router.dart
  features/
    todos/
      data/
        todo_storage.dart
      models/
        todo.dart
      providers/
        todo_list_notifier.dart
      screens/
        home_screen.dart
        add_edit_todo_screen.dart
        todo_details_screen.dart
      widgets/
        todo_tile.dart
```


## To Run the project
1. Install Flutter and Android Studio (or VS Code with Flutter extensions).
2. Extract this project.
3. Open a terminal in the project folder.
4. Run:
   ```bash
   flutter pub get
   flutter run
   ```

## Build for Android
```bash
flutter build apk --release
```
The generated APK is placed under `build/app/outputs/flutter-apk/`. The `build/` directory 

## SharedPreferences
`TodoStorage` saves the task list as JSON in the device's local preferences. The Riverpod `AsyncNotifier` loads it when the app starts and saves after add, edit, toggle, or delete operations. This lets tasks survive app restarts on the same device; it is not cloud backup or cross-device sync.
