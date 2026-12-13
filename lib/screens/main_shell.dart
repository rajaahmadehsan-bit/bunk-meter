import 'dart:async';
import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/firestore_service.dart';
import '../widgets/app_background.dart';
import '../widgets/app_drawer.dart';
import '../widgets/course_loader.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';
import 'semester_screen.dart';

/// Listens to the user's courses in Firestore and hosts the bottom
/// navigation. All create / update / delete calls go through here.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _service = FirestoreService();
  int _index = 0;

  StreamSubscription<List<Course>>? _sub;
  List<Course>? _courses; // null while the first load is in progress
  Object? _error;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  /// "Try again" after an error: show the spinner and subscribe again.
  void _retry() {
    setState(() {
      _courses = null;
      _error = null;
    });
    _subscribe();
  }

  void _subscribe() {
    _sub?.cancel();
    _sub = _service.coursesStream().listen(
          (list) => setState(() {
            _courses = list;
            _error = null;
          }),
          onError: (Object e) => setState(() => _error = e),
        );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _showSnack(String text, {VoidCallback? undo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        action:
            undo == null ? null : SnackBarAction(label: 'Undo', onPressed: undo),
      ));
  }

  /// Firestore writes finish instantly on the device and sync in the
  /// background, so we don't block the UI; we only report failures.
  void _run(Future<void> write, String failMessage) {
    write.catchError((Object e) {
      if (mounted) _showSnack('$failMessage: ${FirestoreService.friendlyError(e)}');
    });
  }

  void _addCourse(Course course) {
    _run(_service.addCourse(course), 'Could not add course');
    _showSnack('${course.name} added');
  }

  void _deleteCourse(Course course) {
    _run(_service.deleteCourse(course.id), 'Could not delete course');
    _showSnack('${course.name} deleted', undo: () {
      _run(_service.restoreCourse(course), 'Could not restore course');
    });
  }

  void _loadSamples() {
    _run(_service.addSampleCourses(), 'Could not add sample courses');
    _showSnack('Sample courses added');
  }

  @override
  Widget build(BuildContext context) {
    final drawer = AppDrawer(
      selectedIndex: _index,
      onSelectTab: (i) => setState(() => _index = i),
    );
    final load = CourseLoadState(
      courses: _courses,
      error: _error,
      onRetry: _retry,
    );

    return Scaffold(
      body: AppBackground(
        light: true,
        child: IndexedStack(
          index: _index,
          children: [
            DashboardScreen(load: load, onAdd: _addCourse, drawer: drawer),
            HomeScreen(
              load: load,
              onAdd: _addCourse,
              onDelete: _deleteCourse,
              onLoadSamples: _loadSamples,
              drawer: drawer,
            ),
            SemesterScreen(load: load, drawer: drawer),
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
