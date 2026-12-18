import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/presentation/utils/export_tasks.dart';
import 'package:task_management/presentation/viewmodel/profile/settings_preferences.dart';

void main() {
  final tasks = [
    TaskEntities(
      id: '1',
      priority: Priority.high,
      complete: true,
      task: TaskData(
        title: 'Belanja, "susu"\nroti',
        dateTime: DateTime.utc(2026, 12, 18, 9),
      ),
    ),
  ];

  test('JSON export is valid and carries task fields', () {
    final decoded = jsonDecode(buildTasksJson(tasks)) as List<dynamic>;
    expect(decoded, hasLength(1));
    expect(decoded.first['title'], 'Belanja, "susu"\nroti');
    expect(decoded.first['complete'], isTrue);
  });

  test('CSV export escapes commas, quotes and newlines', () {
    final csv = buildTasksCsv(tasks);
    expect(csv, contains('"Belanja, ""susu""\nroti"'));
    expect(csv.split('\n').first, 'id,title,dateTime,priority,complete,doing');
  });

  test('settings encode/decode round-trips values', () {
    final prefs = DaylineSettingsPreferences.instance;
    prefs.decode({
      'theme': 'gelap',
      'textSizeIndex': 2,
      'taskReminders': false,
      'autoSync': false,
    });
    final encoded = prefs.encode();
    expect(encoded['theme'], 'gelap');
    expect(encoded['textSizeIndex'], 2);
    expect(encoded['taskReminders'], isFalse);
    expect(prefs.textScale, 1.15);
    // Restore defaults so other tests see a clean state.
    prefs.decode({
      'theme': 'terang',
      'textSizeIndex': 1,
      'taskReminders': true,
      'autoSync': true,
    });
  });
}
