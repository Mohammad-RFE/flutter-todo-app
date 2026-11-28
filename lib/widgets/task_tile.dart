import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final ValueChanged<bool?> onCheckboxChanged;
  final VoidCallback onEdit;

  const TaskTile({
    super.key,
    required this.task,
    required this.onCheckboxChanged,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: ListTile(
        // Checkbox to toggle task completion status
        leading: Checkbox(
          value: task.isDone,
          onChanged: onCheckboxChanged,
        ),
        // Task title (strikethrough and greyed out when completed)
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone ? Colors.grey : null,
          ),
        ),
        // Short task description (if provided)
        subtitle: task.description.isNotEmpty
            ? Text(
                task.description,
                style: TextStyle(
                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                  color: task.isDone ? Colors.grey : null,
                ),
              )
            : null,
        // Edit button (Bonus feature)
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: 'ویرایش کار',
          onPressed: onEdit,
        ),
      ),
    );
  }
}