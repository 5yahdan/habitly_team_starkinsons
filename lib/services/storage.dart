import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

/// Saves data on the phone so it's still there after the app closes.
class Storage {
  static const _tasksKey = 'tasks';

  // ---------- Tasks ----------
  static Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_tasksKey);
    if (saved == null) return [];
    final list = jsonDecode(saved) as List;
    return list
        .map((item) => Task.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await prefs.setString(_tasksKey, data);
  }

  // ---------- Simple values (username, settings) ----------
  static Future<String> loadString(String key, String fallback) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? fallback;
  }

  static Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<double> loadDouble(String key, double fallback) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key) ?? fallback;
  }

  static Future<void> saveDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, value);
  }
}
