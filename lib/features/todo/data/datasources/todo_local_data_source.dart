import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/error/exceptions.dart';
import '../models/todo_model.dart';

abstract class TodoLocalDataSource {
  Future<List<TodoModel>> getTodos();
  Future<TodoModel> getTodoById(int id);
  Future<TodoModel> insertTodo(TodoModel todo);
  Future<TodoModel> updateTodo(TodoModel todo);
  Future<void> deleteTodo(int id);
  Future<void> cacheTodos(List<TodoModel> todos);
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  static Database? _database;
  static const String tableName = 'todos';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'todo_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            isCompleted INTEGER DEFAULT 0,
            createdAt TEXT NOT NULL,
            updatedAt TEXT
          )
        ''');
      },
    );
  }

  @override
  Future<List<TodoModel>> getTodos() async {
    try {
      final db = await database;
      final result = await db.query(
        tableName,
        orderBy: 'createdAt DESC',
      );
      return result.map((json) => TodoModel.fromDatabase(json)).toList();
    } catch (e) {
      throw CacheException('Failed to get todos: $e');
    }
  }

  @override
  Future<TodoModel> getTodoById(int id) async {
    try {
      final db = await database;
      final result = await db.query(
        tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (result.isEmpty) {
        throw CacheException('Todo not found');
      }
      return TodoModel.fromDatabase(result.first);
    } catch (e) {
      throw CacheException('Failed to get todo: $e');
    }
  }

  @override
  Future<TodoModel> insertTodo(TodoModel todo) async {
    try {
      final db = await database;
      final data = todo.toDatabase();
      data.remove('id');
      final id = await db.insert(tableName, data);
      return todo.copyWith(id: id);
    } catch (e) {
      throw CacheException('Failed to insert todo: $e');
    }
  }

  @override
  Future<TodoModel> updateTodo(TodoModel todo) async {
    try {
      final db = await database;
      await db.update(
        tableName,
        todo.toDatabase(),
        where: 'id = ?',
        whereArgs: [todo.id],
      );
      return todo;
    } catch (e) {
      throw CacheException('Failed to update todo: $e');
    }
  }

  @override
  Future<void> deleteTodo(int id) async {
    try {
      final db = await database;
      await db.delete(
        tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw CacheException('Failed to delete todo: $e');
    }
  }

  @override
  Future<void> cacheTodos(List<TodoModel> todos) async {
    try {
      final db = await database;
      final batch = db.batch();

      for (final todo in todos) {
        final data = todo.toDatabase();
        data.remove('id');
        batch.insert(
          tableName,
          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    } catch (e) {
      throw CacheException('Failed to cache todos: $e');
    }
  }
}
