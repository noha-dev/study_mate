import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study_mate/features/tasks/domain/entities/task_entity.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';

class AddTaskBottomSheet extends StatefulWidget {
  final TaskEntity? existing;
  final void Function(TaskEntity) onSave;

  const AddTaskBottomSheet({super.key, this.existing, required this.onSave});

  @override
  State<AddTaskBottomSheet> createState() => _AddTaskBottomSheetState();
}

class _AddTaskBottomSheetState extends State<AddTaskBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  TaskPriority _priority = TaskPriority.medium;
  bool _isGeneralTask = true;
  String? _subjectId;
  String? _subjectName;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _titleCtrl.text = e.title;
      _descCtrl.text = e.description;
      _date = e.date;
      _time = TimeOfDay(hour: e.time.hour, minute: e.time.minute);
      _priority = e.priority;
      _isGeneralTask = e.subjectId == null;
      _subjectId = e.subjectId;
      _subjectName = e.subjectName;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null || _time == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time')),
      );
      return;
    }

    final dtTime = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );

    final task = TaskEntity(
      id: widget.existing?.id ?? '',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      date: _date!,
      time: dtTime,
      priority: _priority,
      isCompleted: widget.existing?.isCompleted ?? false,
      subjectId: _isGeneralTask ? null : _subjectId,
      subjectName: _isGeneralTask ? null : _subjectName,
    );

    widget.onSave(task);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = _date != null
        ? DateFormat.yMMMd().format(_date!)
        : 'Select date';
    final timeFmt = _time != null ? _time!.format(context) : 'Select time';

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.existing == null ? 'Add Task' : 'Edit Task',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('General Task')),
                    ButtonSegment(value: false, label: Text('Subject Task')),
                  ],
                  selected: {_isGeneralTask},
                  onSelectionChanged: (value) => setState(() {
                    _isGeneralTask = value.first;
                    if (_isGeneralTask) {
                      _subjectId = null;
                      _subjectName = null;
                    }
                  }),
                ),
                if (!_isGeneralTask) ...[
                  const SizedBox(height: 10),
                  ValueListenableBuilder(
                    valueListenable: Hive.box<SubjectModel>(
                      HiveBoxes.subjects,
                    ).listenable(),
                    builder: (context, Box<SubjectModel> box, _) {
                      final subjects = box.values.toList();
                      return DropdownButtonFormField<String>(
                        value: _subjectId,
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
                        onChanged: (value) {
                          final subject = subjects.firstWhere(
                            (item) => item.id == value,
                          );
                          setState(() {
                            _subjectId = value;
                            _subjectName = subject.name;
                          });
                        },
                        validator: (value) =>
                            value == null ? 'Select a subject' : null,
                      );
                    },
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _pickDate,
                        child: Text(dateFmt),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _pickTime,
                        child: Text(timeFmt),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: TaskPriority.values.map((p) {
                    final label = p == TaskPriority.high
                        ? 'High'
                        : p == TaskPriority.medium
                        ? 'Medium'
                        : 'Low';
                    final selected = _priority == p;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => setState(() => _priority = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                        ),
                        child: const Text('Create Task'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
