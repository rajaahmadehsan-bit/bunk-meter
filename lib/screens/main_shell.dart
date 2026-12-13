import 'package:flutter/material.dart';
import '../models/course.dart';
import '../widgets/app_background.dart';
import '../widgets/app_drawer.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';
import 'semester_screen.dart';

/// Holds the course list and the bottom navigation. Every change to the
/// list goes through setState here so all tabs update together.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final List<Course> _courses = List.of(dummyCourses);

  void _showSnack(String text, {VoidCallback? undo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        action:
            undo == null ? null : SnackBarAction(label: 'Undo', onPressed: undo),
      ));
  }

  void _addCourse(Course course) {
    setState(() => _courses.add(course));
    _showSnack('${course.name} added');
  }

  void _updateCourse(Course course) {
    setState(() {
      final i = _courses.indexWhere((c) => c.id == course.id);
      if (i != -1) _courses[i] = course;
    });
  }

  void _deleteCourse(Course course) {
    final i = _courses.indexWhere((c) => c.id == course.id);
    if (i == -1) return;
    setState(() => _courses.removeAt(i));
    _showSnack('${course.name} deleted', undo: () {
      setState(() => _courses.insert(i.clamp(0, _courses.length), course));
    });
  }

  @override
  Widget build(BuildContext context) {
    final drawer = AppDrawer(
      selectedIndex: _index,
      onSelectTab: (i) => setState(() => _index = i),
    );

    return Scaffold(
      body: AppBackground(
        light: true,
        child: IndexedStack(
          index: _index,
          children: [
            DashboardScreen(
                courses: _courses, onAdd: _addCourse, drawer: drawer),
            HomeScreen(
              courses: _courses,
              onAdd: _addCourse,
              onUpdate: _updateCourse,
              onDelete: _deleteCourse,
              drawer: drawer,
            ),
            SemesterScreen(courses: _courses, drawer: drawer),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Courses'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Semester'),
        ],
      ),
    );
  }
}
