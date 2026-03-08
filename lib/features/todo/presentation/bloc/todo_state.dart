import 'package:equatable/equatable.dart';

import '../../domain/entities/todo_entity.dart';

enum TodoStatus { initial, loading, success, failure }

class TodoState extends Equatable {
  final TodoStatus status;
  final List<TodoEntity> todos;
  final String? errorMessage;
  final bool isSyncing;

  const TodoState({
    this.status = TodoStatus.initial,
    this.todos = const [],
    this.errorMessage,
    this.isSyncing = false,
  });

  TodoState copyWith({
    TodoStatus? status,
    List<TodoEntity>? todos,
    String? errorMessage,
    bool? isSyncing,
  }) {
    return TodoState(
      status: status ?? this.status,
      todos: todos ?? this.todos,
      errorMessage: errorMessage,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props => [status, todos, errorMessage, isSyncing];
}
