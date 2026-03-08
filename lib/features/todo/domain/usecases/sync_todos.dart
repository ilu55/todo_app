import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/todo_entity.dart';
import '../repositories/todo_repository.dart';

class SyncTodos implements UseCase<List<TodoEntity>, NoParams> {
  final TodoRepository repository;

  SyncTodos(this.repository);

  @override
  Future<Either<Failure, List<TodoEntity>>> call(NoParams params) async {
    return await repository.syncWithRemote();
  }
}
