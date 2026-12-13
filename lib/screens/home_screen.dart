import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../models/course.dart';
import '../widgets/course_card.dart';
import 'add_course_screen.dart';
import 'course_detail_screen.dart';

/// List screen: shows every course with ListView.builder + CourseCard.
/// The list itself is owned by MainShell, which updates it with setState.
class HomeScreen extends StatelessWidget {
  final List<Course> courses;
  final ValueChanged<Course> onAdd;
  final ValueChanged<Course> onUpdate;
  final ValueChanged<Course> onDelete;
  final Widget? drawer;

  const HomeScreen({
    super.key,
    required this.courses,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
    this.drawer,
  });

  /// Opens the Add screen and waits for the new course it returns.
  Future<void> _openAdd(BuildContext context) async {
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => const AddCourseScreen()),
    );
    if (course != null) onAdd(course);
  }

  /// Sends the tapped course forward to the Detail screen.
  Future<void> _openDetail(BuildContext context, Course course) async {
    final updated = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)),
    );
    if (updated != null) onUpdate(updated);
  }

  Future<void> _confirmDelete(BuildContext context, Course course) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete course?'),
        content: Text('Remove "${course.name}" from your list?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) onDelete(course);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('My Courses')),
      drawer: drawer,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('Add course'),
      ),
      body: courses.isEmpty
          ? const Center(child: Text('No courses yet. Tap "Add course".'))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 90),
              itemCount: courses.length,
              itemBuilder: (context, i) {
                final course = courses[i];
                return CourseCard(
                  key: ValueKey(course.id),
                  course: course,
                  onTap: () => _openDetail(context, course),
                  onDelete: () => _confirmDelete(context, course),
                );
              },
            ),
    );
  }
}
