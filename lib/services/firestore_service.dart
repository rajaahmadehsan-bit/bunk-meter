import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course.dart';

/// CRUD for the signed-in user's courses, stored at users/{uid}/courses.
/// Each user can only see the documents under their own uid.
class FirestoreService {
  CollectionReference<Map<String, dynamic>> get _courses {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('courses');
  }

  // Create
  Future<void> addCourse(Course course) {
    return _courses.add({
      ...course.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Puts a deleted course back with its old id (used by "Undo").
  Future<void> restoreCourse(Course course) {
    return _courses.doc(course.id).set({
      ...course.toMap(),
      if (course.createdAt == null) 'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Writes the sample courses in one batch.
  Future<void> addSampleCourses() {
    final batch = FirebaseFirestore.instance.batch();
    final now = DateTime.now();
    for (var i = 0; i < dummyCourses.length; i++) {
      final data = dummyCourses[i].toMap();
      data['createdAt'] = Timestamp.fromDate(now.add(Duration(milliseconds: i)));
      batch.set(_courses.doc(), data);
    }
    return batch.commit();
  }

  // Read
  Stream<List<Course>> coursesStream() {
    return _courses.orderBy('createdAt').snapshots().map(
          (snap) => snap.docs
              .map((d) => Course.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  // Update
  Future<void> updateCourse(Course course) {
    final data = course.toMap()..remove('createdAt');
    return _courses.doc(course.id).update(data);
  }

  // Delete
  Future<void> deleteCourse(String id) => _courses.doc(id).delete();

  /// Turns Firestore errors into a message a student can understand.
  static String friendlyError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to read these courses. '
              'Try logging out and back in.';
        case 'unavailable':
          return 'Cannot reach the server. Check your internet connection.';
        case 'unauthenticated':
          return 'Your session has expired. Please log in again.';
      }
    }
    return 'Something went wrong while loading your courses.';
  }
}
