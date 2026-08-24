import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_storage.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<bool>(HiveBoxes.notificationSettings);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<bool> value, _) => ListView(
          children: [
            SwitchListTile(
              title: const Text('Planner reminders'),
              value: value.get('plannerReminders', defaultValue: true) == true,
              onChanged: (enabled) => box.put('plannerReminders', enabled),
            ),
            SwitchListTile(
              title: const Text('Task reminders'),
              value: value.get('taskReminders', defaultValue: true) == true,
              onChanged: (enabled) => box.put('taskReminders', enabled),
            ),
            SwitchListTile(
              title: const Text('Achievement alerts'),
              value: value.get('achievementAlerts', defaultValue: true) == true,
              onChanged: (enabled) => box.put('achievementAlerts', enabled),
            ),
          ],
        ),
      ),
    );
  }
}
