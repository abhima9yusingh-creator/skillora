import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressService {
  ProgressService._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _attemptsFor(String uid) {
    return _db.collection('users').doc(uid).collection('quizAttempts');
  }

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static Future<void> saveQuizAttempt({
    required String topic,
    required String difficulty,
    required int score,
    required int totalQuestions,
  }) async {
    final uid = _uid;

    if (uid == null) {
      throw Exception('Please sign in to save your learning progress.');
    }

    if (totalQuestions <= 0 || score < 0 || score > totalQuestions) {
      throw ArgumentError('Invalid quiz score.');
    }

    await _attemptsFor(uid).add({
      'topic': topic.trim(),
      'difficulty': difficulty,
      'score': score,
      'totalQuestions': totalQuestions,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchAttempts() {
    final uid = _uid;

    if (uid == null) {
      throw Exception('Please sign in to view your learning progress.');
    }

    return _attemptsFor(uid).orderBy('createdAt', descending: true).snapshots();
  }
}
