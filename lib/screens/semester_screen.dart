import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../constants.dart';
import '../models/course.dart';
import '../widgets/course_loader.dart';

class SemesterScreen extends StatelessWidget {
  final CourseLoadState load;
  final Widget? drawer;

  const SemesterScreen({super.key, required this.load, this.drawer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Semester Plan')),
      drawer: drawer,
      body: CourseLoader(
        load: load,
        builder: (context, list) {
          if (list.isEmpty) {
            return const Center(
                child: Text('Add courses to see your semester plan.'));
          }
          final credits = list.fold<int>(0, (s, c) => s + c.creditHours);
          final planned = list.fold<int>(0, (s, c) => s + c.semesterTotal);
          final held = list.fold<int>(0, (s, c) => s + c.held);
          final remaining = list.fold<int>(0, (s, c) => s + c.remaining);
          final bunks = list.fold<int>(0, (s, c) => s + c.safeBunks);

          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Card(
                color: AppColors.primary,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${list.length} registered courses',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 20,
                        runSpacing: 10,
                        children: [
                          _Info('Credit hours', '$credits'),
                          _Info('Classes planned', '$planned'),
                          _Info('Held so far', '$held'),
                          _Info('Remaining', '$remaining'),
                          _Info('Bunks left (all)', '$bunks'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Required attendance: $kRequiredPercent%',
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...list.map((c) => _SemesterCard(key: ValueKey(c.id), course: c)),
            ],
          );
        },
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;

  const _Info(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

class _SemesterCard extends StatefulWidget {
  final Course course;

  const _SemesterCard({super.key, required this.course});

  @override
  State<_SemesterCard> createState() => _SemesterCardState();
}

class _SemesterCardState extends State<_SemesterCard> {
  int _skip = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.course;
    final skip = _skip > c.remaining ? c.remaining : _skip;
    final finalPct = c.finalPercentIfSkip(skip);
    final ok = finalPct >= kRequiredPercent;
    final progress =
        c.semesterTotal == 0 ? 0.0 : (c.held / c.semesterTotal).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(c.name,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                Chip(label: Text('${c.creditHours} CH')),
              ],
            ),
            Text(
                'Semester progress: ${c.held} of ${c.semesterTotal} classes held (${c.remaining} left)'),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade300,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Number('Allowed absences', '${c.maxAbsences}', Colors.blueGrey),
                _Number('Absent so far', '${c.absences}', Colors.deepOrange),
                _Number('Bunks left', '${c.safeBunks}', c.statusColor),
              ],
            ),
            const SizedBox(height: 4),
            Text(c.statusText,
                style: TextStyle(
                    color: c.statusColor, fontWeight: FontWeight.w600)),
            const Divider(height: 24),
            const Text('What if I skip...',
                style: TextStyle(fontWeight: FontWeight.w600)),
            Row(
              children: [
                IconButton(
                  onPressed: skip > 0 ? () => setState(() => _skip = skip - 1) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$skip more classes',
                    style: const TextStyle(fontSize: 16)),
                IconButton(
                  onPressed: skip < c.remaining
                      ? () => setState(() => _skip = skip + 1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            Text(
              'Final attendance: ${finalPct.toStringAsFixed(1)}%  •  ${ok ? "Safe" : "Below $kRequiredPercent%"}',
              style: TextStyle(
                  color: ok ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold),
            ),
            const Text('(assuming you attend all other remaining classes)',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Number(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}