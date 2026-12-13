import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../models/course.dart';
import '../services/settings_service.dart';
import '../widgets/course_card.dart';
import '../widgets/course_loader.dart';
import 'add_course_screen.dart';
import 'course_detail_screen.dart';

/// Courses list with search box and status filter. The data comes from
/// Firestore through MainShell; the chosen filter is saved in
/// SharedPreferences so it is still selected after a restart.
class HomeScreen extends StatefulWidget {
  final CourseLoadState load;
  final ValueChanged<Course> onAdd;
  final ValueChanged<Course> onDelete;
  final VoidCallback onLoadSamples;
  final Widget? drawer;

  const HomeScreen({
    super.key,
    required this.load,
    required this.onAdd,
    required this.onDelete,
    required this.onLoadSamples,
    this.drawer,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  static const _filterLabels = {
    CourseFilter.all: 'All',
    CourseFilter.safe: 'Safe',
    CourseFilter.atRisk: 'At risk',
    CourseFilter.over: 'Over limit',
  };

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesFilter(Course c, CourseFilter f) => switch (f) {
        CourseFilter.all => true,
        CourseFilter.safe => !c.atRisk,
        CourseFilter.atRisk => c.atRisk && c.canStillPass,
        CourseFilter.over => !c.canStillPass,
      };

  List<Course> _apply(List<Course> all, CourseFilter filter) {
    final q = _query.trim().toLowerCase();
    return all
        .where((c) => _matchesFilter(c, filter))
        .where((c) =>
            q.isEmpty ||
            c.name.toLowerCase().contains(q) ||
            c.code.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _openAdd() async {
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => const AddCourseScreen()),
    );
    if (course != null) widget.onAdd(course);
  }

  void _openDetail(Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)),
    );
  }

  Future<void> _confirmDelete(Course course) async {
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
    if (ok == true) widget.onDelete(course);
  }

  Widget _searchAndFilter(CourseFilter filter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search by name or code',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    ),
              filled: true,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in CourseFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_filterLabels[f]!),
                      selected: filter == f,
                      onSelected: (_) => SettingsService.setCourseFilter(f),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(List<Course> all, CourseFilter filter) {
    if (all.isEmpty) {
      return MessageView(
        icon: Icons.school_outlined,
        title: 'No courses yet',
        message: 'Add your semester courses to start tracking attendance.',
        action: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: _openAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add course'),
            ),
            OutlinedButton.icon(
              onPressed: widget.onLoadSamples,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Load sample courses'),
            ),
          ],
        ),
      );
    }

    final shown = _apply(all, filter);
    return Column(
      children: [
        _searchAndFilter(filter),
        Expanded(
          child: shown.isEmpty
              ? const MessageView(
                  icon: Icons.search_off_rounded,
                  title: 'No matching courses',
                  message: 'Try a different search or filter.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 90),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final course = shown[i];
                    return CourseCard(
                      key: ValueKey(course.id),
                      course: course,
                      onTap: () => _openDetail(course),
                      onDelete: () => _confirmDelete(course),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('My Courses')),
      drawer: widget.drawer,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add course'),
      ),
      body: CourseLoader(
        load: widget.load,
        builder: (context, courses) => ValueListenableBuilder<CourseFilter>(
          valueListenable: SettingsService.courseFilter,
          builder: (context, filter, _) => _list(courses, filter),
        ),
      ),
    );
  }
}
