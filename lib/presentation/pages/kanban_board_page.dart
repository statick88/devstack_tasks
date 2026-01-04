import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as domain;
import 'package:devstack_tasks/presentation/blocs/task/task_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/task/task_event.dart';
import 'package:devstack_tasks/presentation/blocs/task/task_state.dart';
import 'package:devstack_tasks/presentation/blocs/project/project_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/project/project_event.dart';
import 'package:devstack_tasks/presentation/common/theme/app_colors.dart';

class KanbanBoardPage extends StatefulWidget {
  final String projectId;

  const KanbanBoardPage({super.key, required this.projectId});

  @override
  State<KanbanBoardPage> createState() => _KanbanBoardPageState();
}

class _KanbanBoardPageState extends State<KanbanBoardPage> {
  late String _currentProjectId = widget.projectId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskBloc>().add(TaskLoad(_currentProjectId));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DevStack Tasks - Local-First Demo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<TaskBloc>().add(TaskRefresh(_currentProjectId));
            },
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state.isLoading && state.tasks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.tasks.isEmpty && !state.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.task_alt,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '🚀 Local-First Task Management',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create tasks with Enter key\nChange priority with one click\nWorks offline instantly!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddTaskDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Create Your First Task'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<TaskBloc>().add(TaskRefresh(_currentProjectId));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.tasks.length,
              itemBuilder: (context, index) {
                final task = state.tasks[index];
                return _buildTaskCard(context, task);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, domain.Task task) {
    final priorityColor = _getPriorityColor(task.priority);

    Color getTaskBackgroundColor() {
      switch (task.priority) {
        case domain.TaskPriority.low:
          return AppColors.pomodoroBackgroundFocus;
        case domain.TaskPriority.medium:
          return AppColors.pomodoroBackgroundShortBreak;
        case domain.TaskPriority.high:
          return AppColors.pomodoroBackgroundLongBreak;
        case domain.TaskPriority.critical:
          return const Color(0xFF0D0D0D);
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: getTaskBackgroundColor(),
      child: InkWell(
        onTap: () => _showTaskDetails(context, task),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: priorityColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    task.status.name.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(task.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _changeTaskPriority(context, task),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getPriorityColor(task.priority).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _getPriorityColor(task.priority).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            task.priority.name.toUpperCase(),
                            style: TextStyle(
                              color: _getPriorityColor(task.priority),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.edit,
                            size: 12,
                            color: _getPriorityColor(task.priority).withOpacity(0.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                task.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              if (task.description != null && task.description!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  task.description!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showTaskDetails(BuildContext context, domain.Task task) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.pomodoroBackgroundFocus,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  task.status.icon,
                  size: 16,
                  color: _getStatusColor(task.status),
                ),
                const SizedBox(width: 8),
                Text(
                  task.status.name.toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(task.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _changeTaskPriority(context, task),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getPriorityColor(task.priority).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: _getPriorityColor(task.priority).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          task.priority.name.toUpperCase(),
                          style: TextStyle(
                            color: _getPriorityColor(task.priority),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.edit,
                          size: 12,
                          color: _getPriorityColor(task.priority).withOpacity(0.7),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                task.description!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditTaskDialog(context, task);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Task'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<TaskBloc>().add(
                            TaskDelete(task.id, task.projectId),
                          );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete, color: AppColors.error),
                    label: const Text(
                      'Delete',
                      style: TextStyle(color: AppColors.error),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error.withOpacity(0.1),
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _changeTaskPriority(BuildContext context, domain.Task task) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.pomodoroBackgroundFocus,
        title: Text(
          'Change Priority',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: domain.TaskPriority.values.map((priority) {
            return ListTile(
              leading: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getPriorityColor(priority),
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(
                priority.name.toUpperCase(),
                style: TextStyle(
                  color: _getPriorityColor(priority),
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                final updatedTask = task.copyWith(priority: priority);
                context.read<TaskBloc>().add(TaskUpdate(updatedTask));
                Navigator.pop(context);
              },
              selected: task.priority == priority,
              selectedTileColor: _getPriorityColor(priority).withOpacity(0.1),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    domain.TaskPriority priority = domain.TaskPriority.medium;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Create Task Dialog',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.pomodoroBackgroundFocus,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Create Task',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        final task = domain.Task(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          title: value,
                          description: descriptionController.text.isNotEmpty
                              ? descriptionController.text
                              : null,
                          projectId: _currentProjectId,
                          assigneeId: '',
                          storyPoints: 1,
                          priority: priority,
                          status: domain.TaskStatus.todo,
                          createdAt: DateTime.now(),
                        );
                        context.read<TaskBloc>().add(TaskCreate(task));
                        Navigator.pop(context);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Title (press Enter to create)',
                      labelStyle: TextStyle(color: Color(0xB3FFFFFF)),
                      filled: true,
                      fillColor: Color(0x4DFFFFFF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xFF00D4AA), width: 2),
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      labelStyle: TextStyle(color: Color(0xB3FFFFFF)),
                      filled: true,
                      fillColor: Color(0x4DFFFFFF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xFF00D4AA), width: 2),
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        'Priority: ',
                        style: TextStyle(color: Colors.white),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0x4DFFFFFF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButton<domain.TaskPriority>(
                            value: priority,
                            underline: const SizedBox(),
                            dropdownColor: AppColors.pomodoroBackgroundFocus,
                            isExpanded: true,
                            items: domain.TaskPriority.values
                                .map((p) => DropdownMenuItem(
                                      value: p,
                                      child: Text(
                                        p.name.toUpperCase(),
                                        style: TextStyle(
                                          color: _getPriorityColor(p),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              priority = value!;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Color(0xB3FFFFFF)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00D4AA),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (titleController.text.isNotEmpty) {
                            final task = domain.Task(
                              id: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                              title: titleController.text,
                              description: descriptionController.text.isNotEmpty
                                  ? descriptionController.text
                                  : null,
                              projectId: _currentProjectId,
                              assigneeId: '',
                              storyPoints: 1,
                              priority: priority,
                              status: domain.TaskStatus.todo,
                              createdAt: DateTime.now(),
                            );
                            context.read<TaskBloc>().add(TaskCreate(task));
                            Navigator.pop(context);
                          }
                        },
                        child: const Text('Create'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditTaskDialog(BuildContext context, domain.Task task) {
    final titleController = TextEditingController(text: task.title);
    final descriptionController =
        TextEditingController(text: task.description ?? '');
    domain.TaskPriority priority = task.priority;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.pomodoroBackgroundFocus,
        title: const Text(
          'Edit Task',
          style: TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Title',
                  labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                  filled: true,
                  fillColor: AppColors.surfaceVariant.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                  labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                  filled: true,
                  fillColor: AppColors.surfaceVariant.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Priority: ',
                    style: TextStyle(color: Colors.white),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButton<domain.TaskPriority>(
                      value: priority,
                      underline: const SizedBox(),
                      dropdownColor: AppColors.pomodoroBackgroundFocus,
                      items: domain.TaskPriority.values
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(
                                  p.name.toUpperCase(),
                                  style: TextStyle(
                                    color: _getPriorityColor(p),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            priority = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                final updatedTask = task.copyWith(
                  title: titleController.text,
                  description: descriptionController.text.isNotEmpty
                      ? descriptionController.text
                      : null,
                  priority: priority,
                );
                context.read<TaskBloc>().add(TaskUpdate(updatedTask));
                Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(domain.TaskPriority priority) {
    switch (priority) {
      case domain.TaskPriority.low:
        return Colors.green;
      case domain.TaskPriority.medium:
        return Colors.orange;
      case domain.TaskPriority.high:
        return Colors.red;
      case domain.TaskPriority.critical:
        return Colors.purple;
    }
  }

  Color _getStatusColor(domain.TaskStatus status) {
    switch (status) {
      case domain.TaskStatus.todo:
        return Colors.grey;
      case domain.TaskStatus.inProgress:
        return Colors.blue;
      case domain.TaskStatus.review:
        return Colors.yellow;
      case domain.TaskStatus.done:
        return Colors.green;
    }
  }

  IconData _getStatusIcon(domain.TaskStatus status) {
    switch (status) {
      case domain.TaskStatus.todo:
        return Icons.circle_outlined;
      case domain.TaskStatus.inProgress:
        return Icons.play_arrow;
      case domain.TaskStatus.review:
        return Icons.visibility;
      case domain.TaskStatus.done:
        return Icons.check_circle;
    }
  }
}
