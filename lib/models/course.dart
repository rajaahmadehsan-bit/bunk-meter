import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../constants.dart';

/// Main entity of the app: one registered course and its attendance.
class Course {
  final String id;
  final String name;
  final String code;
  final int creditHours;
  final int semesterTotal; // classes planned for the whole semester
  final int held; // classes held so far
  final int attended; // classes attended so far

  const Course({
    required this.id,
    required this.name,
    required this.code,
    required this.creditHours,
    required this.semesterTotal,
    required this.held,
    required this.attended,
  });

  factory Course.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    int n(String key, int fallback) => (d[key] as num?)?.toInt() ?? fallback;
    return Course(
      id: doc.id,
      name: (d['name'] ?? '') as String,
      code: (d['code'] ?? '') as String,
      creditHours: n('creditHours', 3),
      semesterTotal: n('semesterTotal', 48),
      held: n('held', 0),
      attended: n('attended', 0),
    );
  }

  /// Returns a copy with one more class held (and attended if [present]).
  Course markClass({required bool present}) => Course(
        id: id,
        name: name,
        code: code,
        creditHours: creditHours,
        semesterTotal: semesterTotal,
        held: held + 1,
        attended: attended + (present ? 1 : 0),
      );

  double get percentage => held == 0 ? 100 : attended / held * 100;
  int get absences => held - attended;
  int get maxAbsences => (semesterTotal * (100 - kRequiredPercent)) ~/ 100;
  int get bunksLeft => maxAbsences - absences;
  int get remaining => max(0, semesterTotal - held);
  bool get canStillPass => bunksLeft >= 0;
  bool get atRisk => bunksLeft <= 2;
  int get safeBunks => min(max(bunksLeft, 0), remaining);

  /// Final attendance % if you skip [skip] more classes and attend the rest.
  double finalPercentIfSkip(int skip) => semesterTotal == 0
      ? 100
      : (semesterTotal - absences - skip) / semesterTotal * 100;

  Color get statusColor => !canStillPass
      ? Colors.red
      : atRisk
          ? Colors.orange
          : Colors.green;

  String get statusText => !canStillPass
      ? 'Over the absence limit for this semester'
      : safeBunks == 0
          ? 'No bunks left, attend every class'
          : 'You can bunk $safeBunks more';
}

/// Dummy data the app starts with.
const List<Course> dummyCourses = [
  Course(
    id: 'c1',
    name: 'Mobile App Development',
    code: 'CSC303',
    creditHours: 3,
    semesterTotal: 48,
    held: 20,
    attended: 18,
  ),
  Course(
    id: 'c2',
    name: 'Database Systems',
    code: 'CSC271',
    creditHours: 3,
    semesterTotal: 48,
    held: 22,
    attended: 15,
  ),
  Course(
    id: 'c3',
    name: 'Data Structures',
    code: 'CSC211',
    creditHours: 4,
    semesterTotal: 64,
    held: 30,
    attended: 16,
  ),
  Course(
    id: 'c4',
    name: 'Software Engineering',
    code: 'CSE355',
    creditHours: 3,
    semesterTotal: 48,
    held: 18,
    attended: 17,
  ),
  Course(
    id: 'c5',
    name: 'Linear Algebra',
    code: 'MTH231',
    creditHours: 3,
    semesterTotal: 48,
    held: 24,
    attended: 10,
  ),
  Course(
    id: 'c6',
    name: 'Technical Writing',
    code: 'HUM102',
    creditHours: 2,
    semesterTotal: 32,
    held: 12,
    attended: 12,
  ),
];
