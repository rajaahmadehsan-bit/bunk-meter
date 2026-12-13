import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course.dart';

class FirestoreService {
  CollectionReference<Map<String, dynamic>> get _courses {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('courses');
  }

  Future<void> addCourse({
    required String name,
    required int creditHours,
    required int semesterTotal,
    required int held,
    required int attended,
  }) {
    return _courses.add({
      'name': name,
      'creditHours': creditHours,
      'semesterTotal': semesterTotal,
      'held': held,
      'attended': attended,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Course>> coursesStream() {
    return _courses.orderBy('createdAt').snapshots().map(
          (snap) => snap.docs.map((d) => Course.fromDoc(d)).toList(),
        );
  }

  Future<void> markAttendance(String id, {required bool present}) {
    return _courses.doc(id).update({
      'held': FieldValue.increment(1),
      if (present) 'attended': FieldValue.increment(1),
    });
  }

  Future<void> deleteCourse(String id) => _courses.doc(id).delete();
}