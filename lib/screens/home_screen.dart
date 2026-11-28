import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  static const String _storageKey = 'todo_tasks_list';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load persisted tasks from SharedPreferences
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? savedTasks = prefs.getStringList(_storageKey);
    if (savedTasks != null) {
      setState(() {
        _tasks = savedTasks.map((item) => Task.fromJson(item)).toList();
      });
    }
  }

  // Save current tasks list to SharedPreferences
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encodedTasks = _tasks.map((t) => t.toJson()).toList();
    await prefs.setStringList(_storageKey, encodedTasks);
  }

  // Calculate remaining incomplete tasks
  int get _remainingTasksCount {
    return _tasks.where((task) => !task.isDone).length;
  }

  // Navigate to AddTaskScreen to create a new task
  Future<void> _navigateToAddTask() async {
    final Task? newTask = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );

    if (newTask != null) {
      setState(() {
        _tasks.add(newTask);
      });
      _saveTasks();
    }
  }

  // Navigate to AddTaskScreen in edit mode
  Future<void> _navigateToEditTask(int index) async {
    final Task? updatedTask = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(existingTask: _tasks[index]),
      ),
    );

    if (updatedTask != null) {
      setState(() {
        _tasks[index] = updatedTask;
      });
      _saveTasks();
    }
  }

  // Delete task with SnackBar Undo option
  void _deleteTask(int index) {
    final removedTask = _tasks[index];
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('کار «${removedTask.title}» حذف شد'),
        action: SnackBarAction(
          label: 'بازگردانی',
          onPressed: () {
            setState(() {
              _tasks.insert(index, removedTask);
            });
            _saveTasks();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('کارهای من (باقی‌مانده: $_remainingTasksCount)'),
        actions: [
          // Toggle Light/Dark Theme (Bonus feature)
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'تغییر تم برنامه',
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: _tasks.isEmpty
          ? const Center(
              child: Text(
                'هیچ کاری ثبت نشده است!\nبرای افزودن کار جدید دکمه + را بزنید.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Dismissible(
                  key: Key(task.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _deleteTask(index),
                  child: TaskTile(
                    task: task,
                    onCheckboxChanged: (value) {
                      setState(() {
                        task.isDone = value ?? false;
                      });
                      _saveTasks();
                    },
                    onEdit: () => _navigateToEditTask(index),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTask,
        tooltip: 'افزودن کار جدید',
        child: const Icon(Icons.add),
      ),
    );
  }
}