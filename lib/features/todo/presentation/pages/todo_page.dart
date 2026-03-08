import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/todo_entity.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/add_todo_dialog.dart';
import '../widgets/todo_item.dart';

class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo App'),
        centerTitle: true,
        actions: [
          BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) {
              return IconButton(
                icon: state.isSyncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_sync),
                onPressed: state.isSyncing
                    ? null
                    : () {
                        context.read<TodoBloc>().add(SyncTodosEvent());
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Syncing with remote server...'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                tooltip: 'Sync with API',
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<TodoBloc, TodoState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == TodoStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == TodoStatus.failure && state.todos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage ?? 'An error occurred',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TodoBloc>().add(LoadTodosEvent());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state.todos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.checklist, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No todos yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the + button to add a new todo',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () {
                      context.read<TodoBloc>().add(SyncTodosEvent());
                    },
                    icon: const Icon(Icons.cloud_download),
                    label: const Text('Load sample from API'),
                  ),
                ],
              ),
            );
          }

          final completedCount =
              state.todos.where((todo) => todo.isCompleted).length;
          final totalCount = state.todos.length;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      context,
                      'Total',
                      totalCount.toString(),
                      Icons.list,
                    ),
                    _buildStatItem(
                      context,
                      'Completed',
                      completedCount.toString(),
                      Icons.check_circle,
                    ),
                    _buildStatItem(
                      context,
                      'Pending',
                      (totalCount - completedCount).toString(),
                      Icons.pending,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: state.todos.length,
                  itemBuilder: (context, index) {
                    final todo = state.todos[index];
                    return TodoItem(
                      todo: todo,
                      onToggle: () {
                        context.read<TodoBloc>().add(
                              ToggleTodoEvent(todo: todo),
                            );
                      },
                      onDelete: () {
                        _showDeleteConfirmation(context, todo);
                      },
                      onEdit: () {
                        _showEditDialog(context, todo);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _showAddDialog(BuildContext context) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => const AddTodoDialog(),
    );

    if (result != null && context.mounted) {
      context.read<TodoBloc>().add(
            AddTodoEvent(
              title: result['title']!,
              description: result['description']!,
            ),
          );
    }
  }

  void _showEditDialog(BuildContext context, TodoEntity todo) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AddTodoDialog(
        initialTitle: todo.title,
        initialDescription: todo.description,
        isEditing: true,
      ),
    );

    if (result != null && context.mounted) {
      context.read<TodoBloc>().add(
            UpdateTodoEvent(
              todo: todo.copyWith(
                title: result['title'],
                description: result['description'],
                updatedAt: DateTime.now(),
              ),
            ),
          );
    }
  }

  void _showDeleteConfirmation(BuildContext context, TodoEntity todo) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Todo'),
        content: Text('Are you sure you want to delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<TodoBloc>().add(DeleteTodoEvent(id: todo.id!));
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
