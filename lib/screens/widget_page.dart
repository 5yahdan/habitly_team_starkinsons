import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import 'landing_page.dart';

/// The "Widget" tab: set up and preview the home screen widget.
class WidgetPage extends StatefulWidget {
  final List<Task> tasks;
  const WidgetPage({super.key, required this.tasks});

  @override
  State<WidgetPage> createState() => _WidgetPageState();
}

class _WidgetPageState extends State<WidgetPage> {
  String _size = 'Medium';
  final Set<String> _tags = {}; // none picked = show all tags

  static const _sizes = ['Small', 'Medium', 'Large'];
  static const _taskCount = {'Small': 1, 'Medium': 3, 'Large': 5};
  static const _previewWidth = {
    'Small': 150.0,
    'Medium': 200.0,
    'Large': 260.0,
  };

  List<Task> get _previewTasks {
    return widget.tasks
        .where((t) => !t.done)
        .where((t) => _tags.isEmpty || t.tags.any(_tags.contains))
        .take(_taskCount[_size]!)
        .toList();
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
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

  @override
  Widget build(BuildContext context) {
    final preview = _previewTasks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        Text(
          'Home screen widget',
          style: GoogleFonts.fraunces(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: HabitlyColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pin your tasks to your phone’s home screen.',
          style: TextStyle(fontSize: 14, color: HabitlyColors.muted),
        ),

        // Size
        _label('Size'),
        SegmentedButton<String>(
          segments: [
            for (final size in _sizes)
              ButtonSegment(value: size, label: Text(size)),
          ],
          selected: {_size},
          onSelectionChanged: (s) => setState(() => _size = s.first),
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: HabitlyColors.terracotta,
            selectedForegroundColor: Colors.white,
            foregroundColor: HabitlyColors.ink,
            side: const BorderSide(color: HabitlyColors.outline),
          ),
        ),

        // Tags
        _label('Show tasks tagged'),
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
                  color: _tags.contains(tag) ? Colors.white : HabitlyColors.ink,
                ),
                side: const BorderSide(color: HabitlyColors.outline),
                shape: const StadiumBorder(),
              ),
          ],
        ),

        // Preview
        Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 10),
          child: Text(
            'PREVIEW',
            style: GoogleFonts.fraunces(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: HabitlyColors.ink,
            ),
          ),
        ),
        Container(
          height: 280,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF3F382E), // a phone's home screen
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: _previewWidth[_size],
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF4EA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HABITLY',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1,
                    color: HabitlyColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                if (preview.isEmpty)
                  const Text(
                    'No tasks to show',
                    style: TextStyle(fontSize: 12, color: HabitlyColors.muted),
                  ),
                for (final task in preview)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 5, right: 8),
                          decoration: const BoxDecoration(
                            color: HabitlyColors.terracotta,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: HabitlyColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Adding to the home screen is coming soon'),
                  ),
                );
            },
            style: FilledButton.styleFrom(
              backgroundColor: HabitlyColors.terracotta,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Add to home screen',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
