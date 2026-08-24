import 'package:flutter/material.dart';

class TaskCheckbox extends StatefulWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const TaskCheckbox({super.key, required this.value, required this.onChanged});

  @override
  State<TaskCheckbox> createState() => _TaskCheckboxState();
}

class _TaskCheckboxState extends State<TaskCheckbox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    if (widget.value) _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant TaskCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onChanged(!widget.value),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final color = Color.lerp(
            Colors.grey,
            Colors.deepPurple,
            _ctrl.value,
          )!;
          return Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: _ctrl.value > 0.5
                ? Icon(Icons.check, color: Colors.deepPurple)
                : Icon(Icons.circle_outlined, color: Colors.grey),
          );
        },
      ),
    );
  }
}
