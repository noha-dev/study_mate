import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_mate/features/pomodoro/presentation/cubit/pomodoro_cubit.dart';
import 'package:study_mate/features/pomodoro/presentation/cubit/pomodoro_state.dart';
import 'package:study_mate/features/pomodoro/domain/entities/pomodoro_session.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  late PomodoroCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = PomodoroCubit();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pomodoro Timer'),
          actions: [
            IconButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/pomodoro-statistics'),
              icon: const Icon(Icons.bar_chart),
            ),
            IconButton(
              onPressed: () => Navigator.pushNamed(context, '/settings'),
              icon: const Icon(Icons.settings),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                'Stay focused and study efficiently',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 18),
              BlocBuilder<PomodoroCubit, PomodoroState>(
                builder: (context, state) {
                  int remaining = 25 * 60;
                  PomodoroMode mode = PomodoroMode.focus;
                  if (state is PomodoroRunning) {
                    remaining = state.remainingSeconds;
                    mode = state.session.currentMode;
                  }
                  if (state is PomodoroPaused) {
                    remaining = state.remainingSeconds;
                    mode = state.session.currentMode;
                  }
                  return Column(
                    children: [
                      // Timer card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF8A7CFF)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              width: 200,
                              height: 200,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: remaining / (25 * 60),
                                    strokeWidth: 10,
                                    color: Colors.white,
                                    backgroundColor: Colors.white24,
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _formatTime(remaining),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        mode == PomodoroMode.focus
                                            ? 'Focus Session'
                                            : mode == PomodoroMode.shortBreak
                                            ? 'Short Break'
                                            : 'Long Break',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  onPressed: () => context
                                      .read<PomodoroCubit>()
                                      .startTimer(),
                                  child: const Text('Start'),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => context
                                      .read<PomodoroCubit>()
                                      .pauseTimer(),
                                  child: const Text('Pause'),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => context
                                      .read<PomodoroCubit>()
                                      .resetTimer(),
                                  child: const Text('Reset'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Mode selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: PomodoroMode.values
                            .map(
                              (m) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: ChoiceChip(
                                  label: Text(
                                    m == PomodoroMode.focus
                                        ? 'Focus'
                                        : m == PomodoroMode.shortBreak
                                        ? 'Short Break'
                                        : 'Long Break',
                                  ),
                                  selected: false,
                                  onSelected: (_) => context
                                      .read<PomodoroCubit>()
                                      .changeMode(m),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      // Summary card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF8A7CFF)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Sessions Today',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  '6',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: const [
                                Text(
                                  'Total Focus',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  '2h 30m',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
