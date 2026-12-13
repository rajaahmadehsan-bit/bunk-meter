import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/firestore_service.dart';

/// Current state of loading the courses from Firestore.
class CourseLoadState {
  final List<Course>? courses; // null = still loading
  final Object? error;
  final VoidCallback onRetry;

  const CourseLoadState({
    required this.courses,
    required this.error,
    required this.onRetry,
  });
}

/// Shows a spinner while loading, a friendly error with "Try again" if
/// loading failed, and otherwise calls [builder] with the course list.
class CourseLoader extends StatelessWidget {
  final CourseLoadState load;
  final Widget Function(BuildContext context, List<Course> courses) builder;

  const CourseLoader({super.key, required this.load, required this.builder});

  @override
  Widget build(BuildContext context) {
    final error = load.error;
    if (error != null) {
      return MessageView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load your courses',
        message: FirestoreService.friendlyError(error),
        action: FilledButton.icon(
          onPressed: load.onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      );
    }
    final courses = load.courses;
    if (courses == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Loading your courses...'),
          ],
        ),
      );
    }
    return builder(context, courses);
  }
}

/// Centered icon + title + message, used for empty and error states.
class MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.primary),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant)),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
