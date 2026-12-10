import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import '../services/storage.dart';
import 'landing_page.dart';
import 'new_task_page.dart';
import 'widget_page.dart';
import 'settings_page.dart';

/// The main screen after signing up. Holds the tasks and the bottom bar.
class HomePage extends StatefulWidget {
  final String username;
  const HomePage({super.key, this.username = ''});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;
  bool _loading = true;
  String _username = '';
  final List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  // LOCAL STORAGE: load the saved tasks and username when the app opens
  Future<void> _loadSaved() async {
    if (widget.username.isNotEmpty) {
      await Storage.saveString('username', widget.username);
    }
    final name = await Storage.loadString('username', '');
    final saved = await Storage.loadTasks();
    if (!mounted) return;
    setState(() {
      _username = name;
      _tasks
        ..clear()
        ..addAll(saved);
      _loading = false;
    });
  }

  // LOCAL STORAGE: save after every change
  void _saveTasks() => Storage.saveTasks(_tasks);

  void _showMessage(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  // CREATE
  void _addTask(Task task) {
    setState(() {
      _tasks.add(task);
      _tabIndex = 0; // back to Home
    });
    _saveTasks();
    _showMessage('Saved "${task.title}"');
  }

  // UPDATE: open the form filled in with the task
  void _editTask(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (routeContext) => Scaffold(
          body: SafeArea(
            child: NewTaskPage(
              task: task,
              onSave: (updated) {
                Navigator.pop(routeContext);
                _replaceTask(task, updated);
              },
              onBack: () => Navigator.pop(routeContext),
            ),
          ),
        ),
      ),
    );
  }

  void _replaceTask(Task oldTask, Task newTask) {
    final index = _tasks.indexOf(oldTask);
    if (index == -1) return;
    setState(() => _tasks[index] = newTask);
    _saveTasks();
    _showMessage('Updated "${newTask.title}"');
  }

  // UPDATE: tick a task done or not done
  void _toggleDone(Task task) {
    final index = _tasks.indexOf(task);
    if (index == -1) return;
    setState(() => _tasks[index] = task.copyWith(done: !task.done));
    _saveTasks();
  }

  // DELETE, with Undo
  void _deleteTask(Task task) {
    final index = _tasks.indexOf(task);
    if (index == -1) return;
    setState(() => _tasks.removeAt(index));
    _saveTasks();
    _showMessage(
      'Deleted "${task.title}"',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          setState(() => _tasks.insert(index, task));
          _saveTasks();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: HabitlyColors.terracotta,
                ),
              )
            // IndexedStack keeps each tab's state when you switch tabs
            : IndexedStack(
                index: _tabIndex,
                children: [
                  _HomeTab(
                    username: _username,
                    tasks: _tasks,
                    onAdd: () => setState(() => _tabIndex = 1),
                    onEdit: _editTask,
                    onToggleDone: _toggleDone,
                    onDelete: _deleteTask,
                  ),
                  NewTaskPage(
                    onSave: _addTask,
                    onBack: () => setState(() => _tabIndex = 0),
                  ),
                  WidgetPage(tasks: _tasks),
                  const SettingsPage(),
                ],
              ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (index) => setState(() => _tabIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: HabitlyColors.background,
        selectedItemColor: HabitlyColors.terracotta,
        unselectedItemColor: HabitlyColors.muted,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box_outlined),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Widget'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// What the Home tab shows.
class _HomeTab extends StatelessWidget {
  final String username;
  final List<Task> tasks;
  final VoidCallback onAdd;
  final void Function(Task) onEdit;
  final void Function(Task) onToggleDone;
  final void Function(Task) onDelete;

  const _HomeTab({
    required this.username,
    required this.tasks,
    required this.onAdd,
    required this.onEdit,
    required this.onToggleDone,
    required this.onDelete,
  });

  static const _cardColor = Color(0xFFE9DCC6);
  static const _tileColor = Color(0xFFFAF4EA);

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String get _today {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    // DYNAMIC LISTVIEW: item 0 is the top part, the rest are the tasks
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: tasks.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildTop();
        return _taskTile(tasks[index - 1]);
      },
    );
  }

  Widget _buildTop() {
    final open = tasks.where((t) => !t.done).toList();
    final almostDue = open.where((t) => t.daysLeft <= 1).toList()
      ..sort((a, b) => a.due.compareTo(b.due));
    final highest = open.where((t) => t.priority == 'High').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Greeting, date and + button
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username.isEmpty ? _greeting : '$_greeting, $username',
                    style: GoogleFonts.fraunces(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: HabitlyColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _today,
                    style: const TextStyle(
                      fontSize: 13,
                      color: HabitlyColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              tooltip: 'New task',
              style: IconButton.styleFrom(
                backgroundColor: HabitlyColors.terracotta,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        if (tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(
              child: Text(
                'No tasks yet. Tap + to add one.',
                style: TextStyle(fontSize: 14, color: HabitlyColors.muted),
              ),
            ),
          ),

        if (almostDue.isNotEmpty) ...[
          _sectionTitle('Almost due'),
          _cardRow(almostDue, _dueCard),
          const SizedBox(height: 24),
        ],
        if (highest.isNotEmpty) ...[
          _sectionTitle('Highest priority'),
          _cardRow(highest, _priorityCard),
          const SizedBox(height: 24),
        ],
        if (tasks.isNotEmpty) ...[
          _sectionTitle('Work in progress'),
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'Tap to edit. Tick when done. Swipe left to delete.',
              style: TextStyle(fontSize: 12, color: HabitlyColors.muted),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.fraunces(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: HabitlyColors.ink,
        ),
      ),
    );
  }

  /// LAYOUTBUILDER: 2 cards per row on phones, 4 on wide screens.
  Widget _cardRow(List<Task> list, Widget Function(Task) buildCard) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth >= 600 ? 4 : 2;
        return Row(
          children: [
            for (int i = 0; i < perRow; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: i < list.length ? buildCard(list[i]) : const SizedBox(),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _smallLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 0.8,
        color: HabitlyColors.muted,
      ),
    );
  }

  Widget _cardTitle(String text) {
    return Text(
      text,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.fraunces(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: HabitlyColors.ink,
      ),
    );
  }

  Widget _dueCard(Task task) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _smallLabel(task.dueLabel),
          const SizedBox(height: 8),
          Expanded(child: _cardTitle(task.title)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _tileColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              task.priority,
              style: const TextStyle(fontSize: 12, color: HabitlyColors.ink),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priorityCard(Task task) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _smallLabel(task.tags.isEmpty ? 'No tag' : task.tags.first),
          const SizedBox(height: 8),
          Expanded(child: _cardTitle(task.title)),
          Text(
            task.dueLabel,
            style: const TextStyle(fontSize: 12, color: HabitlyColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _taskTile(Task task) {
    final subtitle = task.tags.isEmpty
        ? task.dueLabel
        : '${task.tags.first} · ${task.dueLabel}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ObjectKey(task),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete(task),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: HabitlyColors.terracotta,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.delete_outline, color: Colors.white),
        ),
        child: Material(
          color: _tileColor,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onEdit(task),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 16, 6),
              child: Row(
                children: [
                  Checkbox(
                    value: task.done,
                    onChanged: (_) => onToggleDone(task),
                    shape: const CircleBorder(),
                    activeColor: HabitlyColors.terracotta,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 15,
                            color: task.done
                                ? HabitlyColors.muted
                                : HabitlyColors.ink,
                            decoration: task.done
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: HabitlyColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
