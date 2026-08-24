import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_mate/cubits.dart';
import 'package:study_mate/home.dart';
import 'package:study_mate/planner.dart';
import 'package:study_mate/profile.dart';
import 'package:study_mate/subjects.dart';
import 'package:study_mate/tasks.dart';

class MainLayout extends StatelessWidget {
  MainLayout({super.key});

  final List<Widget> pages = [
    home(),
    subjects(),
    planner(),
    tasks(),
    profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<NavCubit, int>(
        builder: (context, index) {
          return IndexedStack(index: index, children: pages);
        },
      ),
      bottomNavigationBar: BlocBuilder<NavCubit, int>(
        builder: (context, index) {
          return BottomNavigationBar(
            backgroundColor: Theme.of(
              context,
            ).bottomNavigationBarTheme.backgroundColor,
            selectedItemColor: Theme.of(context).colorScheme.primary,
            unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
            currentIndex: index,
            type: BottomNavigationBarType.fixed,
            onTap: (newIndex) {
              context.read<NavCubit>().changeIndex(newIndex);
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.subject),
                label: 'Subjects',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.subject_outlined),
                label: 'Planner',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.task_outlined),
                label: 'Tasks',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
