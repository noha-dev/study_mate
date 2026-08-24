import 'package:flutter/material.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';

class PomodoroStatisticsScreen extends StatelessWidget {
  const PomodoroStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = HivePomodoroRepository().history();
    final now = DateTime.now();
    final today = history
        .where((item) => _sameDay(item.completedAt, now))
        .length;
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final weekly = history
        .where((item) => !item.completedAt.isBefore(weekStart))
        .length;
    final monthly = history
        .where(
          (item) =>
              item.completedAt.year == now.year &&
              item.completedAt.month == now.month,
        )
        .length;
    final totalMinutes = history.fold<int>(
      0,
      (sum, item) => sum + item.focusMinutes,
    );
    final stats = <String, String>{
      'Total Focus Time': '${totalMinutes ~/ 60}h ${totalMinutes % 60}m',
      'Total Sessions': '${history.length}',
      "Today's Sessions": '$today',
      'Weekly Sessions': '$weekly',
      'Monthly Sessions': '$monthly',
      'Longest Focus Streak': '${_longestStreak(history)} days',
      'Completed Cycles': '${history.length}',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Pomodoro Statistics')),
      body: ListView(
        children: stats.entries
            .map(
              (entry) => Card(
                child: ListTile(
                  title: Text(entry.key),
                  trailing: Text(entry.value),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _longestStreak(List<PomodoroCompletionModel> history) {
    final days =
        history
            .map(
              (item) => DateTime(
                item.completedAt.year,
                item.completedAt.month,
                item.completedAt.day,
              ),
            )
            .toSet()
            .toList()
          ..sort();
    var longest = 0;
    var current = 0;
    DateTime? previous;
    for (final day in days) {
      final previousDay = previous;
      current = previousDay != null && day.difference(previousDay).inDays == 1
          ? current + 1
          : 1;
      if (current > longest) longest = current;
      previous = day;
    }
    return longest;
  }
}
