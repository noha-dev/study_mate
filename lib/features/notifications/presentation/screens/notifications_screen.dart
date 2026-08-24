import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<NotificationModel>(HiveBoxes.notifications);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<NotificationModel> value, _) {
          final items = value.values.toList()
            ..sort((a, b) {
              if (a.isRead != b.isRead) return a.isRead ? 1 : -1;
              return b.createdAt.compareTo(a.createdAt);
            });
          final groups = <String, List<NotificationModel>>{};
          for (final item in items) {
            final age = DateTime.now().difference(item.createdAt).inDays;
            final group = age == 0
                ? 'Today'
                : age == 1
                ? 'Yesterday'
                : age < 7
                ? 'This Week'
                : 'Earlier';
            groups.putIfAbsent(group, () => []).add(item);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Text(
                'Notification settings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _preferenceTile('plannerReminders', 'Planner reminders'),
              _preferenceTile('taskReminders', 'Task reminders'),
              _preferenceTile('achievementAlerts', 'Achievement alerts'),
              const Divider(),
              if (items.isEmpty) ...[
                const SizedBox(height: 70),
                Icon(
                  Icons.notifications_none,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'No notifications yet',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Your activities and reminders will appear here.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
              for (final group in [
                'Today',
                'Yesterday',
                'This Week',
                'Earlier',
              ])
                if (groups[group] != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Text(
                      group,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ...groups[group]!.map(
                    (item) => _NotificationTile(item: item),
                  ),
                ],
            ],
          );
        },
      ),
    );
  }

  Widget _preferenceTile(String key, String title) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    value:
        Hive.box<bool>(
          HiveBoxes.notificationSettings,
        ).get(key, defaultValue: true) ==
        true,
    onChanged: (value) =>
        Hive.box<bool>(HiveBoxes.notificationSettings).put(key, value),
  );
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});
  final NotificationModel item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(item.id),
      background: Container(
        color: colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => HiveNotificationRepository().delete(item.id),
      child: Card(
        color: item.isRead
            ? Theme.of(context).cardColor
            : colors.primaryContainer,
        child: ListTile(
          leading: Icon(
            item.type == 'achievement'
                ? Icons.emoji_events_outlined
                : Icons.notifications_outlined,
            color: colors.primary,
          ),
          title: Text(
            item.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(item.body),
          trailing: item.isRead
              ? null
              : Icon(Icons.circle, size: 9, color: colors.primary),
          onTap: () => HiveNotificationRepository().markRead(item.id),
        ),
      ),
    );
  }
}
