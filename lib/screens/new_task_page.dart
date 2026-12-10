import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import 'landing_page.dart';

/// The New task form. With a task given, it becomes "Edit task".
class NewTaskPage extends StatefulWidget {
  final Task? task;
  final void Function(Task) onSave;
  final VoidCallback onBack;

  const NewTaskPage({
    super.key,
    this.task,
    required this.onSave,
    required this.onBack,
  });

  @override
  State<NewTaskPage> createState() => _NewTaskPageState();
}

class _NewTaskPageState extends State<NewTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  static const _timeOptions = [
    '15 min',
    '30 min',
    '1 hour',
    '2 hours',
    'Half a day',
  ];
  static const _reminderOptions = [
    'No reminder',
    '10 minutes before',
    '1 hour before',
    '1 day before',
  ];

  late String _timeToComplete;
  late String _reminder;
  late DateTime _due;
  late String _priority;
  final Set<String> _tags = {};

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _fillForm(widget.task);
  }

  /// Fills the form with a task's values, or with defaults for a new task.
  void _fillForm(Task? task) {
    _titleController.text = task?.title ?? '';
    _descriptionController.text = task?.description ?? '';
    _timeToComplete = task?.timeToComplete ?? '30 min';
    _reminder = task?.reminder ?? '1 hour before';
    _due = task?.due ?? DateTime.now().add(const Duration(days: 1));
    _priority = task?.priority ?? 'Medium';
    _tags
      ..clear()
      ..addAll(task?.tags ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _due.isBefore(today) ? today : _due,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _due = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSave(
      Task(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        timeToComplete: _timeToComplete,
        reminder: _reminder,
        due: _due,
        priority: _priority,
        tags: _tags.toList(),
        done: widget.task?.done ?? false,
      ),
    );

    // A new-task form empties itself for the next task
    if (!_isEditing) {
      FocusScope.of(context).unfocus();
      setState(() => _fillForm(null));
    }
  }

  InputDecoration _fieldStyle() {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFE9DCC6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(
          color: HabitlyColors.terracotta,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: HabitlyColors.ink,
        ),
      ),
    );
  }

  /// A rounded field that opens a list of choices.
  Widget _dropdown(
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    return InputDecorator(
      decoration: _fieldStyle().copyWith(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: HabitlyColors.background,
          borderRadius: BorderRadius.circular(16),
          items: [
            for (final option in options)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (newValue) {
            if (newValue != null) onChanged(newValue);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 24, 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(
                    Icons.chevron_left,
                    color: HabitlyColors.terracotta,
                    size: 30,
                  ),
                  tooltip: 'Back',
                ),
                Text(
                  _isEditing ? 'Edit task' : 'New task',
                  style: GoogleFonts.fraunces(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: HabitlyColors.ink,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Title'),
                  TextFormField(
                    controller: _titleController,
                    decoration: _fieldStyle(),
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'Please give the task a title'
                        : null,
                  ),

                  _label('Description'),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: _fieldStyle(),
                    minLines: 3,
                    maxLines: 3,
                  ),

                  _label('Time to complete'),
                  _dropdown(
                    _timeToComplete,
                    _timeOptions,
                    (value) => setState(() => _timeToComplete = value),
                  ),

                  _label('Reminder'),
                  _dropdown(
                    _reminder,
                    _reminderOptions,
                    (value) => setState(() => _reminder = value),
                  ),

                  _label('Due'),
                  InkWell(
                    onTap: _pickDue,
                    borderRadius: BorderRadius.circular(24),
                    child: InputDecorator(
                      decoration: _fieldStyle().copyWith(
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: HabitlyColors.muted,
                        ),
                      ),
                      child: Text(
                        dueLabelFor(_due),
                        style: const TextStyle(
                          fontSize: 14,
                          color: HabitlyColors.ink,
                        ),
                      ),
                    ),
                  ),

                  _label('Priority'),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Low', label: Text('Low')),
                      ButtonSegment(value: 'Medium', label: Text('Medium')),
                      ButtonSegment(value: 'High', label: Text('High')),
                    ],
                    selected: {_priority},
                    onSelectionChanged: (s) =>
                        setState(() => _priority = s.first),
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: HabitlyColors.terracotta,
                      selectedForegroundColor: Colors.white,
                      foregroundColor: HabitlyColors.ink,
                      side: const BorderSide(color: HabitlyColors.outline),
                    ),
                  ),

                  _label('Tags'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in taskTags)
                        FilterChip(
                          label: Text(tag),
                          selected: _tags.contains(tag),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _tags.add(tag);
                              } else {
                                _tags.remove(tag);
                              }
                            });
                          },
                          showCheckmark: false,
                          selectedColor: HabitlyColors.terracotta,
                          backgroundColor: HabitlyColors.buttonFill,
                          labelStyle: TextStyle(
                            color: _tags.contains(tag)
                                ? Colors.white
                                : HabitlyColors.ink,
                          ),
                          side: const BorderSide(color: HabitlyColors.outline),
                          shape: const StadiumBorder(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: HabitlyColors.terracotta,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        _isEditing ? 'Save changes' : 'Save task',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
