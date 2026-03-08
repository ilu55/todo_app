# Todo App - Clean Architecture Flutter

A production-ready TODO application built with Flutter, demonstrating **Clean Architecture** principles with proper separation of concerns, comprehensive error handling, BLoC state management, and a modern Material 3 UI.

## Features

- **CRUD Operations** - Create, Read, Update, and Delete todos
- **Toggle Completion** - Mark todos as complete/incomplete with visual feedback
- **Remote Sync** - Sync todos with remote API (JSONPlaceholder)
- **Offline Storage** - Local SQLite database with caching support
- **Network Detection** - Automatic connectivity monitoring
- **Statistics Dashboard** - View total, completed, and pending todos at a glance
- **Pull to Sync** - Refresh data from remote API
- **Material 3 Design** - Modern UI with light/dark theme support
- **Error Handling** - Graceful error handling with user-friendly messages

---

## Architecture

This project follows **Clean Architecture** principles, ensuring:

- **Separation of Concerns** - Each layer has a specific responsibility
- **Testability** - Layers can be tested independently
- **Maintainability** - Easy to modify and extend
- **Scalability** - New features can be added without affecting existing code

### Architecture Layers

```
+-------------------------------------------------------------+
|                    PRESENTATION LAYER                        |
|  +-----------+  +----------+  +-------------------------+   |
|  |  Widgets  |  |  Pages   |  |    BLoC (State Mgmt)    |   |
|  +-----------+  +----------+  +-------------------------+   |
+-------------------------------------------------------------+
                              |
                              v
+-------------------------------------------------------------+
|                      DOMAIN LAYER                            |
|  +-----------+  +----------+  +-------------------------+   |
|  | Entities  |  | UseCases |  | Repository (Interface)  |   |
|  +-----------+  +----------+  +-------------------------+   |
+-------------------------------------------------------------+
                              |
                              v
+-------------------------------------------------------------+
|                       DATA LAYER                             |
|  +-----------+  +----------+  +-------------------------+   |
|  |  Models   |  |DataSource|  | Repository (Impl)       |   |
|  +-----------+  +----------+  +-------------------------+   |
+-------------------------------------------------------------+
```

### Why Clean Architecture?

| Benefit | Description |
|---------|-------------|
| **Dependency Rule** | Dependencies point inward. Domain layer has no external dependencies. |
| **Framework Independence** | Business logic doesn't depend on Flutter or any framework. |
| **Testability** | Each layer can be unit tested in isolation with mocks. |
| **UI Independence** | UI can be changed without affecting business logic. |
| **Database Independence** | Can swap SQLite for any other database easily. |

---

## Project Structure

```
lib/
|-- main.dart                              # App entry point
|-- injection_container.dart               # Dependency Injection (GetIt)
|
|-- core/                                  # Shared/Core functionality
|   |-- constants/
|   |   +-- api_constants.dart            # API base URL, timeouts
|   |-- error/
|   |   |-- failures.dart                 # Failure classes
|   |   +-- exceptions.dart               # Exception classes
|   |-- network/
|   |   +-- network_info.dart             # Network connectivity check
|   +-- usecases/
|       +-- usecase.dart                  # Abstract UseCase base class
|
+-- features/
    +-- todo/                              # Feature module
        |
        |-- domain/                        # Business Logic Layer
        |   |-- entities/
        |   |   +-- todo_entity.dart      # Core data class
        |   |-- repositories/
        |   |   +-- todo_repository.dart  # Abstract repository
        |   +-- usecases/
        |       |-- get_todos.dart        # Get all todos
        |       |-- add_todo.dart         # Add new todo
        |       |-- update_todo.dart      # Update todo
        |       |-- delete_todo.dart      # Delete todo
        |       +-- sync_todos.dart       # Sync with server
        |
        |-- data/                          # Data Layer
        |   |-- datasources/
        |   |   |-- todo_local_data_source.dart   # SQLite operations
        |   |   +-- todo_remote_data_source.dart  # REST API (Dio)
        |   |-- models/
        |   |   +-- todo_model.dart       # JSON/DB serialization
        |   +-- repositories/
        |       +-- todo_repository_impl.dart     # Repository implementation
        |
        +-- presentation/                  # UI Layer
            |-- bloc/
            |   |-- todo_bloc.dart        # Business logic component
            |   |-- todo_event.dart       # User actions/events
            |   +-- todo_state.dart       # UI state
            |-- pages/
            |   +-- todo_page.dart        # Main screen
            +-- widgets/
                |-- todo_item.dart        # Todo card widget
                +-- add_todo_dialog.dart  # Add/Edit dialog
```

### Folder Responsibilities

| Folder | Purpose |
|--------|---------|
| `core/` | Shared utilities, constants, error handling, and base classes |
| `features/` | Feature modules following Clean Architecture |
| `domain/` | Pure Dart business logic - no Flutter imports |
| `data/` | Data handling - APIs, databases, repositories |
| `presentation/` | UI components - BLoC, pages, widgets |

---

## Tech Stack

| Technology | Purpose |
|------------|---------|
| **Flutter** | UI Framework |
| **Dart** | Programming Language |
| **flutter_bloc** | State Management |
| **get_it** | Dependency Injection |
| **dartz** | Functional Programming (Either type) |
| **dio** | HTTP Client |
| **sqflite** | SQLite Local Database |
| **connectivity_plus** | Network Detection |
| **equatable** | Value Equality |

---

## Getting Started

### Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (^3.7.2 or higher)
- **Dart SDK** (^3.0.0 or higher)
- **Android Studio** / **VS Code** with Flutter extensions
- **Xcode** (for iOS development on macOS)
- **Git**

### Verify Flutter Installation

```bash
flutter doctor
```

Ensure all checkmarks are green before proceeding.

---

## Installation & Setup

### Step 1: Clone the Repository

```bash
git clone https://github.com/ilu55/todo-clean-architecture.git
cd todo-clean-architecture
```

### Step 2: Install Dependencies

```bash
flutter pub get
```

### Step 3: Run the App

#### On Android Emulator/Device

```bash
flutter run
```

#### On iOS Simulator/Device (macOS only)

```bash
flutter run -d ios
```

#### On Web

```bash
flutter run -d chrome
```

#### Run in Debug Mode with Verbose Logging

```bash
flutter run --verbose
```

---

## Build for Production

### Android APK

```bash
flutter build apk --release
```

The APK will be located at `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

### iOS (macOS only)

```bash
flutter build ios --release
```

---

## Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run a specific test file
flutter test test/features/todo/domain/usecases/get_todos_test.dart
```

---

## Data Flow

```
User Interaction
       |
       v
+-------------+
|    Event    |  (e.g., AddTodoEvent)
+-------------+
       |
       v
+-------------+
|    BLoC     |  Processes event
+-------------+
       |
       v
+-------------+
|  Use Case   |  Executes business logic
+-------------+
       |
       v
+-------------+
| Repository  |  Orchestrates data sources
+-------------+
       |
       +--------------+
       v              v
+-----------+  +--------------+
|   Local   |  |    Remote    |
|   SQLite  |  |     API      |
+-----------+  +--------------+
       |
       v
+-------------+
|   Either    |  (Success or Failure)
+-------------+
       |
       v
+-------------+
|    State    |  New state emitted
+-------------+
       |
       v
+-------------+
|     UI      |  Rebuilds with new data
+-------------+
```

---

## API Reference

This app uses **JSONPlaceholder** as a mock REST API.

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/todos?_limit=20` | GET | Fetch todos list |
| `/todos/:id` | GET | Fetch single todo |
| `/todos` | POST | Create new todo |
| `/todos/:id` | PUT | Update todo |
| `/todos/:id` | DELETE | Delete todo |

**Base URL:** `https://jsonplaceholder.typicode.com`

---

## Error Handling

The app uses functional error handling with the `Either` type from `dartz`:

```dart
Either<Failure, List<TodoEntity>> result = await repository.getTodos();

result.fold(
  (failure) => emit(TodoState.failure(failure.message)),
  (todos) => emit(TodoState.success(todos)),
);
```

### Failure Types

| Failure | Cause |
|---------|-------|
| `ServerFailure` | API/Server errors |
| `CacheFailure` | Local database errors |
| `NetworkFailure` | No internet connection |

---

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## Author

**Iliyas Meman**

- Email: [memonilyas786@gmail.com](mailto:memonilyas786@gmail.com)
- GitHub: [github.com/ilu55](https://github.com/ilu55)
- LinkedIn: [linkedin.com/in/iliyas-meman-7a7a9b91](https://www.linkedin.com/in/iliyas-meman-7a7a9b91/)

---

## Acknowledgments

- [Flutter](https://flutter.dev/) - Google's UI toolkit
- [BLoC Library](https://bloclibrary.dev/) - State management
- [JSONPlaceholder](https://jsonplaceholder.typicode.com/) - Free fake API
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html) - Uncle Bob's Clean Architecture

---

<p align="center">
  Made with Flutter
</p>