import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../constants.dart';
import '../models/course.dart';
import '../widgets/course_loader.dart';
import '../services/auth_service.dart';
import 'add_course_screen.dart';

class DashboardScreen extends StatelessWidget {
  final CourseLoadState load;
  final ValueChanged<Course> onAdd;
  final Widget? drawer;

  const DashboardScreen({
    super.key,
    required this.load,
    required this.onAdd,
    this.drawer,
  });

  /// Opens the Add screen and passes the returned course up to MainShell.
  Future<void> _openAdd(BuildContext context) async {
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => const AddCourseScreen()),
    );
    if (course != null) onAdd(course);
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (ok == true) await AuthService().logout();
  }

  @override
  Widget build(BuildContext context) {
    final name = FirebaseAuth.instance.currentUser?.displayName ?? 'Student';

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: drawer,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: CourseLoader(
        load: load,
        builder: (context, list) {
          final held = list.fold<int>(0, (s, c) => s + c.held);
          final attended = list.fold<int>(0, (s, c) => s + c.attended);
          final overall = held == 0 ? null : attended / held * 100;
          final safeCount = list.where((c) => !c.atRisk).length;
          final riskCount = list.length - safeCount;
          final totalBunks = list.fold<int>(0, (s, c) => s + c.safeBunks);
          final attention = list.where((c) => c.atRisk).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      Color.lerp(AppColors.primary, Colors.black, 0.4)!,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hello, $name',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          const Text('Overall attendance',
                              style: TextStyle(color: Colors.white70)),
                          Text(
                            overall == null
                                ? '--'
                                : '${overall.toStringAsFixed(1)}%',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 74,
                      height: 74,
                      child: CircularProgressIndicator(
                        value: ((overall ?? 0) / 100).clamp(0.0, 1.0),
                        strokeWidth: 8,
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _StatTile(
                      icon: Icons.menu_book,
                      value: '${list.length}',
                      label: 'Courses',
                      color: AppColors.primary),
                  _StatTile(
                      icon: Icons.check_circle,
                      value: '$safeCount',
                      label: 'Safe',
                      color: Colors.green),
                  _StatTile(
                      icon: Icons.warning_amber_rounded,
                      value: '$riskCount',
                      label: 'At risk',
                      color: Colors.orange),
                  _StatTile(
                      icon: Icons.beach_access,
                      value: '$totalBunks',
                      label: 'Bunks left',
                      color: Colors.teal),
                ],
              ),
              const SizedBox(height: 18),
              if (list.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(Icons.school_outlined, size: 48),
                        const SizedBox(height: 8),
                        const Text('No courses yet',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text(
                            'Add your semester courses to start tracking.'),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _openAdd(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Add course'),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                const Text('Needs attention',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (attention.isEmpty)
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.thumb_up, color: Colors.green),
                      title: Text('All courses are safe'),
                      subtitle: Text('Keep it up!'),
                    ),
                  )
                else
                  ...attention.map(
                    (c) => Card(
                      child: ListTile(
                        leading: Icon(Icons.warning_amber_rounded,
                            color: c.statusColor),
                        title: Text(c.name),
                        subtitle: Text(
                            '${c.percentage.toStringAsFixed(1)}% (need $kRequiredPercent%)\n${c.statusText}'),
                        isThreeLine: true,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openAdd(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add another course'),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}