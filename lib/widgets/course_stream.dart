import 'package:flutter/material.dart';
import '../models/course.dart';

class CourseStream extends StatelessWidget {
  final Stream<List<Course>> stream;
  final Widget Function(BuildContext context, List<Course> courses) builder;

  const CourseStream({super.key, required this.stream, required this.builder});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Course>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: ${snap.error}'),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return builder(context, snap.data!);
      },
    );
  }
}