import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/usecases/add_todo.dart';
import '../../domain/usecases/delete_todo.dart';
import '../../domain/usecases/get_todos.dart';
import '../../domain/usecases/sync_todos.dart';
import '../../domain/usecases/update_todo.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodos getTodos;
  final AddTodo addTodo;
  final UpdateTodo updateTodo;
  final DeleteTodo deleteTodo;
  final SyncTodos syncTodos;

  TodoBloc({
    required this.getTodos,
    required this.addTodo,
    required this.updateTodo,
    required this.deleteTodo,
    required this.syncTodos,
  }) : super(const TodoState()) {
    on<LoadTodosEvent>(_onLoadTodos);
    on<AddTodoEvent>(_onAddTodo);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<ToggleTodoEvent>(_onToggleTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<SyncTodosEvent>(_onSyncTodos);
  }

  Future<void> _onLoadTodos(
    LoadTodosEvent event,
    Emitter<TodoState> emit,
  ) async {
    emit(state.copyWith(status: TodoStatus.loading));

    final result = await getTodos(NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: failure.message,
      )),
      (todos) => emit(state.copyWith(
        status: TodoStatus.success,
        todos: todos,
      )),
    );
  }

  Future<void> _onAddTodo(
    AddTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final todo = TodoEntity(
      title: event.title,
      description: event.description,
      createdAt: DateTime.now(),
    );

    final result = await addTodo(AddTodoParams(todo: todo));

    await result.fold(
      (failure) async => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (newTodo) async {
        // Reload todos from database to ensure list is in sync
        final todosResult = await getTodos(NoParams());
        todosResult.fold(
          (failure) => emit(state.copyWith(
            errorMessage: failure.message,
          )),
          (todos) => emit(state.copyWith(
            todos: todos,
          )),
        );
      },
    );
  }

  Future<void> _onUpdateTodo(
    UpdateTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await updateTodo(UpdateTodoParams(todo: event.todo));

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (updatedTodo) {
        final updatedTodos = state.todos.map((todo) {
          return todo.id == updatedTodo.id ? updatedTodo : todo;
        }).toList();
        emit(state.copyWith(todos: updatedTodos));
      },
    );
  }

  Future<void> _onToggleTodo(
    ToggleTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final updatedTodo = event.todo.copyWith(
      isCompleted: !event.todo.isCompleted,
      updatedAt: DateTime.now(),
    );

    final result = await updateTodo(UpdateTodoParams(todo: updatedTodo));

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (todo) {
        final updatedTodos = state.todos.map((t) {
          return t.id == todo.id ? todo : t;
        }).toList();
        emit(state.copyWith(todos: updatedTodos));
      },
    );
  }

  Future<void> _onDeleteTodo(
    DeleteTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await deleteTodo(DeleteTodoParams(id: event.id));

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (_) {
        final updatedTodos =
            state.todos.where((todo) => todo.id != event.id).toList();
        emit(state.copyWith(todos: updatedTodos));
      },
    );
  }

  Future<void> _onSyncTodos(
    SyncTodosEvent event,
    Emitter<TodoState> emit,
  ) async {
    emit(state.copyWith(isSyncing: true));

    final result = await syncTodos(NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        isSyncing: false,
        errorMessage: failure.message,
      )),
      (todos) => emit(state.copyWith(
        isSyncing: false,
        todos: todos,
      )),
    );
  }
}
