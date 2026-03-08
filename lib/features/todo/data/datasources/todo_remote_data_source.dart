import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/todo_model.dart';

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos();
  Future<TodoModel> getTodoById(int id);
  Future<TodoModel> createTodo(TodoModel todo);
  Future<TodoModel> updateTodo(TodoModel todo);
  Future<void> deleteTodo(int id);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final Dio dio;

  TodoRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<TodoModel>> getTodos() async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.todosEndpoint}',
        queryParameters: {'_limit': 20},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) {
          return TodoModel(
            id: json['id'] as int,
            title: json['title'] as String? ?? '',
            description: 'Synced from API',
            isCompleted: json['completed'] as bool? ?? false,
            createdAt: DateTime.now(),
          );
        }).toList();
      } else {
        throw ServerException('Failed to fetch todos');
      }
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<TodoModel> getTodoById(int id) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.todosEndpoint}/$id',
      );

      if (response.statusCode == 200) {
        final json = response.data;
        return TodoModel(
          id: json['id'] as int,
          title: json['title'] as String? ?? '',
          description: 'Fetched from API',
          isCompleted: json['completed'] as bool? ?? false,
          createdAt: DateTime.now(),
        );
      } else {
        throw ServerException('Failed to fetch todo');
      }
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<TodoModel> createTodo(TodoModel todo) async {
    try {
      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.todosEndpoint}',
        data: {
          'title': todo.title,
          'completed': todo.isCompleted,
          'userId': 1,
        },
      );

      if (response.statusCode == 201) {
        return todo.copyWith(id: response.data['id'] as int);
      } else {
        throw ServerException('Failed to create todo');
      }
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<TodoModel> updateTodo(TodoModel todo) async {
    try {
      final response = await dio.put(
        '${ApiConstants.baseUrl}${ApiConstants.todosEndpoint}/${todo.id}',
        data: {
          'id': todo.id,
          'title': todo.title,
          'completed': todo.isCompleted,
          'userId': 1,
        },
      );

      if (response.statusCode == 200) {
        return todo;
      } else {
        throw ServerException('Failed to update todo');
      }
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<void> deleteTodo(int id) async {
    try {
      final response = await dio.delete(
        '${ApiConstants.baseUrl}${ApiConstants.todosEndpoint}/$id',
      );

      if (response.statusCode != 200) {
        throw ServerException('Failed to delete todo');
      }
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Unexpected error: $e');
    }
  }
}
