import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage.dart';
import 'landing_page.dart';

/// The "Settings" tab. Choices are saved on the phone.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _theme = 'Light';
  String _sound = 'Chime';
  double _volume = 0.7;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // LOCAL STORAGE: load saved settings
  Future<void> _loadSettings() async {
    final theme = await Storage.loadString('theme', 'Light');
    final sound = await Storage.loadString('sound', 'Chime');
    final volume = await Storage.loadDouble('volume', 0.7);
    if (!mounted) return;
    setState(() {
      _theme = theme;
      _sound = sound;
      _volume = volume;
    });
  }

  ButtonStyle get _segmentStyle => SegmentedButton.styleFrom(
    selectedBackgroundColor: HabitlyColors.terracotta,
    selectedForegroundColor: Colors.white,
    foregroundColor: HabitlyColors.ink,
    side: const BorderSide(color: HabitlyColors.outline),
  );

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 10),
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

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
    final silent = _sound == 'Silent';

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        Text(
          'Settings',
          style: GoogleFonts.fraunces(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: HabitlyColors.ink,
          ),
        ),

        _sectionTitle('Theme'),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Light', label: Text('Light')),
            ButtonSegment(value: 'Dark', label: Text('Dark')),
          ],
          selected: {_theme},
          onSelectionChanged: (s) {
            setState(() => _theme = s.first);
            Storage.saveString('theme', _theme);
          },
          showSelectedIcon: false,
          style: _segmentStyle,
        ),

        _sectionTitle('Notifications'),
        _label('Sound'),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Chime', label: Text('Chime')),
            ButtonSegment(value: 'Bell', label: Text('Bell')),
            ButtonSegment(value: 'Marimba', label: Text('Marimba')),
            ButtonSegment(value: 'Silent', label: Text('Silent')),
          ],
          selected: {_sound},
          onSelectionChanged: (s) {
            setState(() => _sound = s.first);
            Storage.saveString('sound', _sound);
          },
          showSelectedIcon: false,
          style: _segmentStyle,
        ),
        const SizedBox(height: 20),

        _label(silent ? 'Volume: off' : 'Volume: ${(_volume * 100).round()}%'),
        Slider(
          value: _volume,
          onChanged: silent ? null : (value) => setState(() => _volume = value),
          onChangeEnd: (value) => Storage.saveDouble('volume', value),
          activeColor: HabitlyColors.terracotta,
          inactiveColor: HabitlyColors.outline,
        ),
      ],
    );
  }
}
