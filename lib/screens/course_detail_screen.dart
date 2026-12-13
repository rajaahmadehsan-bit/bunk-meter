import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../constants.dart';
import '../models/course.dart';
import '../widgets/screen_background.dart';

/// Shows one course. The selected [Course] arrives through the constructor.
/// When the user goes back, the (possibly updated) course is returned with
/// Navigator.pop(context, course).
class CourseDetailScreen extends StatefulWidget {
  final Course course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late Course _course = widget.course;
  int _skip = 0;

  void _mark(bool present) {
    if (_course.held >= _course.semesterTotal) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('All classes for this semester are already held')));
      return;
    }
    setState(() => _course = _course.markClass(present: present));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(present ? 'Marked present' : 'Marked absent'),
        duration: const Duration(seconds: 1),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final c = _course;
    final color = c.statusColor;
    final diff = c.percentage - kRequiredPercent;
    final skip = _skip > c.remaining ? c.remaining : _skip;
    final finalPct = c.finalPercentIfSkip(skip);
    final ok = finalPct >= kRequiredPercent;

    // Intercept back (app bar arrow and system back) to return the course.
    return PopScope<Course>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, _course);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Course Detail')),
        body: ScreenBackground(
          image: 'assets/images/bg_detail.jpg',
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                Text(
                  '${c.code}  •  ${c.creditHours} credit hrs  •  Required: $kRequiredPercent%',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),

                // Big percentage circle
                Center(
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: color, width: 10),
                    ),
                    child: Center(
                      child: Text(
                        '${c.percentage.toStringAsFixed(0)}%',
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    _StatBox(value: '${c.attended}', label: 'Attended'),
                    _StatBox(value: '${c.held}', label: 'Held'),
                    _StatBox(value: '${c.absences}', label: 'Missed'),
                  ],
                ),
                const SizedBox(height: 16),

                // Status message
                Card(
                  color: Color.lerp(Colors.white, color, 0.12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                            c.canStillPass
                                ? Icons.check_circle
                                : Icons.warning_amber_rounded,
                            color: color,
                            size: 36),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(c.statusText,
                              style: const TextStyle(fontSize: 16)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Mark today's class
                const Text("Mark today's class",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _mark(true),
                        icon: const Icon(Icons.check),
                        label: const Text('Present'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _mark(false),
                        style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white),
                        icon: const Icon(Icons.close),
                        label: const Text('Absent'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Attendance rule container
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EAF6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Attendance rule',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Minimum required: $kRequiredPercent%'),
                      Text(
                          'Your current attendance: ${c.percentage.toStringAsFixed(1)}% '
                          '(${diff.abs().toStringAsFixed(1)}% ${diff >= 0 ? 'above' : 'below'} the limit)'),
                      Text(
                          'Allowed absences this semester: ${c.maxAbsences}'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // What-if simulator
                const Text('What-if simulator',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('If I miss next'),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: skip > 0
                                      ? () => setState(() => _skip = skip - 1)
                                      : null,
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text('$skip',
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold)),
                                IconButton(
                                  onPressed: skip < c.remaining
                                      ? () => setState(() => _skip = skip + 1)
                                      : null,
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                            const Text('classes'),
                          ],
                        ),
                        const Divider(),
                        Text(
                          'Final attendance would be ${finalPct.toStringAsFixed(1)}%',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: ok ? AppColors.green : AppColors.red),
                        ),
                        const Text(
                            '(assuming you attend all other remaining classes)',
                            style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
