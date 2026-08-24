import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<NotificationModel>(HiveBoxes.notifications);
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<NotificationModel> value, _) {
        final count = value.values.where((item) => !item.isRead).length;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => Navigator.pushNamed(context, '/notifications'),
              icon: Icon(Icons.notifications_outlined, color: color),
              tooltip: 'Notifications',
            ),
            if (count > 0)
              Positioned(
                right: 5,
                top: 3,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 17,
                    minHeight: 17,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onError,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
