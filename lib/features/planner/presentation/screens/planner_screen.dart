import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study_mate/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:study_mate/features/planner/presentation/cubit/planner_state.dart';
import 'package:study_mate/features/planner/domain/entities/session_entity.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/features/notifications/presentation/widgets/notification_bell.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  late PlannerCubit _cubit;
  DateTime _selected = DateTime.now();

  @override
  void initState() {
    super.initState();
    _cubit = PlannerCubit();
    _cubit.getSessions();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  List<DateTime> _weekDates() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(
      7,
      (i) => DateTime(monday.year, monday.month, monday.day + i),
    );
  }

  void _openAdd([SessionEntity? existing]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        String? subjectId = existing?.subjectId;
        String? subjectName = existing?.subject;
        final titleCtrl = TextEditingController(text: existing?.title ?? '');
        DateTime date = existing?.startTime ?? DateTime.now();
        TimeOfDay start = TimeOfDay.fromDateTime(
          existing?.startTime ?? DateTime.now(),
        );
        TimeOfDay end = TimeOfDay.fromDateTime(
          existing?.endTime ?? DateTime.now().add(const Duration(hours: 1)),
        );
        SessionPriority priority = existing?.priority ?? SessionPriority.medium;

        Future<void> pickDate() async {
          final picked = await showDatePicker(
            context: ctx,
            initialDate: date,
            firstDate: DateTime.now().subtract(const Duration(days: 365)),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (picked != null) date = picked;
        }

        Future<void> pickTimeStart() async {
          final p = await showTimePicker(context: ctx, initialTime: start);
          if (p != null) start = p;
        }

        Future<void> pickTimeEnd() async {
          final p = await showTimePicker(context: ctx, initialTime: end);
          if (p != null) end = p;
        }

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValueListenableBuilder(
                  valueListenable: Hive.box<SubjectModel>(
                    HiveBoxes.subjects,
                  ).listenable(),
                  builder: (context, Box<SubjectModel> box, _) {
                    final subjects = box.values.toList();
                    return DropdownButtonFormField<String>(
                      value: subjects.any((item) => item.id == subjectId)
                          ? subjectId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Select Subject',
                      ),
                      items: subjects
                          .map(
                            (subject) => DropdownMenuItem(
                              value: subject.id,
                              child: Text(subject.name),
                            ),
                          )
                          .toList(),
                      onChanged: subjects.isEmpty
                          ? null
                          : (value) {
                              final selected = subjects.firstWhere(
                                (item) => item.id == value,
                              );
                              subjectId = selected.id;
                              subjectName = selected.name;
                            },
                      validator: (value) =>
                          value == null ? 'Select a subject' : null,
                    );
                  },
                ),
                if (subjectName == null)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'No subjects available. Create a subject before creating study sessions.',
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Session Title'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: pickDate,
                        child: Text(DateFormat.yMMMd().format(date)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: pickTimeStart,
                        child: Text(start.format(ctx)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: pickTimeEnd,
                        child: Text(end.format(ctx)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: SessionPriority.values
                      .map(
                        (p) => ChoiceChip(
                          label: Text(p.name),
                          selected: priority == p,
                          onSelected: (_) {
                            priority = p;
                            setState(() {});
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (subjectId == null) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Select a subject before creating a session.',
                                ),
                              ),
                            );
                            return;
                          }
                          final s = SessionEntity(
                            id: existing?.id ?? '',
                            subject: subjectName ?? '',
                            title: titleCtrl.text.trim(),
                            startTime: DateTime(
                              date.year,
                              date.month,
                              date.day,
                              start.hour,
                              start.minute,
                            ),
                            endTime: DateTime(
                              date.year,
                              date.month,
                              date.day,
                              end.hour,
                              end.minute,
                            ),
                            priority: priority,
                            subjectId: subjectId,
                          );
                          if (existing == null) {
                            _cubit.addSession(s);
                          } else {
                            _cubit.updateSession(existing.id, s);
                          }
                          Navigator.of(ctx).pop();
                        },
                        child: Text(
                          existing == null ? 'Create Session' : 'Update',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final week = _weekDates();
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<PlannerCubit, PlannerState>(
        builder: (context, state) {
          final sessions = state is PlannerLoaded
              ? state.sessions
              : <SessionEntity>[];

          final daySessions = sessions
              .where(
                (s) =>
                    s.startTime.year == _selected.year &&
                    s.startTime.month == _selected.month &&
                    s.startTime.day == _selected.day,
              )
              .toList();

          int completed = sessions.where((s) => s.isCompleted).length;
          int planned = sessions.length;
          int remaining = planned - completed;
          double percent = planned == 0 ? 0 : completed / planned;

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            floatingActionButton: FloatingActionButton.extended(
              heroTag: 'planner_fab',
              onPressed: () => _openAdd(),
              label: const Text('+ Plan New Session'),
              icon: const Icon(Icons.add),
              backgroundColor: const Color(0xFF6C63FF),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Study Planner',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF252538),
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Organize your study sessions',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const NotificationBell(),
                    ],
                  ),
                  const SizedBox(height: 22),
                  // Weekly selector
                  SizedBox(
                    height: 84,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: week.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final d = week[index];
                        final selected =
                            d.year == _selected.year &&
                            d.month == _selected.month &&
                            d.day == _selected.day;
                        return GestureDetector(
                          onTap: () => setState(() => _selected = d),
                          child: Container(
                            width: 84,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: selected
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF6C63FF),
                                        Color(0xFF8A7CFF),
                                      ],
                                    )
                                  : null,
                              color: selected
                                  ? null
                                  : Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(DateFormat.E().format(d)),
                                const SizedBox(height: 6),
                                Text(
                                  DateFormat.d().format(d),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Overview card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF8A7CFF)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 84,
                          height: 84,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: percent,
                                strokeWidth: 8,
                                color: Colors.white,
                                backgroundColor: Colors.white24,
                              ),
                              Text(
                                '${(percent * 100).toInt()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Today\'s Overview',
                                style: TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Focus on what matters',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _stat('Planned', planned.toString()),
                                  const SizedBox(width: 12),
                                  _stat('Completed', completed.toString()),
                                  const SizedBox(width: 12),
                                  _stat('Remaining', remaining.toString()),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Study Sessions',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF252538),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Timeline
                  Column(
                    children: daySessions.map((s) {
                      final status = s.isCompleted
                          ? 'Completed'
                          : (s.startTime.isBefore(DateTime.now()) &&
                                    s.endTime.isAfter(DateTime.now())
                                ? 'In Progress'
                                : 'Upcoming');
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: _shadow(),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          leading: Container(
                            width: 10,
                            height: 56,
                            decoration: BoxDecoration(
                              color: _priorityColor(s.priority),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          title: Text(
                            s.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${s.subject} • ${DateFormat.jm().format(s.startTime)} - ${DateFormat.jm().format(s.endTime)} • $status',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.more_horiz),
                            onPressed: () => _openAdd(s),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  // Daily schedule groups placeholder
                  const Text(
                    'Daily Schedule',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _scheduleGroup(
                    'Morning',
                    daySessions.where((s) => s.startTime.hour < 12).toList(),
                  ),
                  _scheduleGroup(
                    'Afternoon',
                    daySessions
                        .where(
                          (s) =>
                              s.startTime.hour >= 12 && s.startTime.hour < 18,
                        )
                        .toList(),
                  ),
                  _scheduleGroup(
                    'Evening',
                    daySessions.where((s) => s.startTime.hour >= 18).toList(),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );

  Widget _scheduleGroup(String title, List<SessionEntity> sessions) {
    if (sessions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No sessions in $title',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }
    return Column(
      children: sessions
          .map(
            (s) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                boxShadow: _shadow(),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFF0EFFF),
                  child: Icon(Icons.book_outlined, color: Color(0xFF6C63FF)),
                ),
                title: Text(
                  s.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${DateFormat.jm().format(s.startTime)} - ${DateFormat.jm().format(s.endTime)}',
                ),
                trailing: Text(
                  '${s.duration.inMinutes} min',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Color _priorityColor(SessionPriority priority) => switch (priority) {
    SessionPriority.high => const Color(0xFFE95C65),
    SessionPriority.medium => Colors.orange,
    SessionPriority.low => const Color(0xFF35B77B),
  };

  List<BoxShadow> _shadow() => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
}
