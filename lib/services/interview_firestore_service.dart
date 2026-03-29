import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/interview_qa.dart';
import '../models/gemini_eval_result.dart';

/// Service for managing interview sessions in Firestore
class InterviewFirestoreService {
  // Singleton pattern
  InterviewFirestoreService._();
  static final InterviewFirestoreService instance = InterviewFirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _sessionsCollection = 'interview_sessions';
  static const String _answersSubcollection = 'answers';

  /// Create a new interview session in Firestore
  /// Returns the session document ID
  Future<String> createSession({
    required String userId,
    required String position,
    required String difficulty,
    required List<InterviewQA> selectedQuestions,
  }) async {
    try {
      // Create session document
      final sessionRef = _firestore.collection(_sessionsCollection).doc();
      
      await sessionRef.set({
        'userId': userId,
        'position': position,
        'difficulty': difficulty,
        'createdAt': FieldValue.serverTimestamp(),
        'totalQuestions': selectedQuestions.length,
        'questionIds': selectedQuestions.map((q) => q.id).toList(),
        'status': 'in_progress',
        'geminiModel': 'gemini-2.5-flash',
        'appVersion': '1.0.0',
      });

      // Pre-create answer documents with questions and correct answers
      final batch = _firestore.batch();
      for (int i = 0; i < selectedQuestions.length; i++) {
        final qa = selectedQuestions[i];
        final answerRef = sessionRef
            .collection(_answersSubcollection)
            .doc(i.toString());

        batch.set(answerRef, {
          'index': i,
          'questionId': qa.id,
          'questionText': qa.question,
          'correctAnswer': qa.answer,
          'category': qa.category,
          'difficulty': qa.difficulty,
          'userAnswer': '',
          'createdAt': FieldValue.serverTimestamp(),
          'submittedAt': null,
          'feedback': null,
          'score': null,
          'strengths': null,
          'improvements': null,
        });
      }

      await batch.commit();

      return sessionRef.id;
    } catch (e) {
      print('Error creating session: $e');
      rethrow;
    }
  }

  /// Submit a user's answer for a question
  Future<void> submitAnswer({
    required String sessionId,
    required int index,
    required String userAnswer,
    GeminiEvalResult? eval,
  }) async {
    try {
      final answerRef = _firestore
          .collection(_sessionsCollection)
          .doc(sessionId)
          .collection(_answersSubcollection)
          .doc(index.toString());

      final updateData = <String, dynamic>{
        'userAnswer': userAnswer,
        'submittedAt': FieldValue.serverTimestamp(),
      };

      // Add evaluation data if provided
      if (eval != null) {
        updateData['feedback'] = eval.feedback;
        updateData['score'] = eval.score;
        updateData['strengths'] = eval.strengths;
        updateData['improvements'] = eval.improvements;
      }

      await answerRef.update(updateData);
    } catch (e) {
      print('Error submitting answer: $e');
      rethrow;
    }
  }

  /// Mark session as completed
  Future<void> completeSession(String sessionId) async {
    try {
      await _firestore
          .collection(_sessionsCollection)
          .doc(sessionId)
          .update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error completing session: $e');
      rethrow;
    }
  }

  /// Get all answers for a session
  Future<List<Map<String, dynamic>>> getSessionAnswers(String sessionId) async {
    try {
      final snapshot = await _firestore
          .collection(_sessionsCollection)
          .doc(sessionId)
          .collection(_answersSubcollection)
          .orderBy('index')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting session answers: $e');
      return [];
    }
  }

  /// Get session data
  Future<Map<String, dynamic>?> getSession(String sessionId) async {
    try {
      final doc = await _firestore
          .collection(_sessionsCollection)
          .doc(sessionId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      print('Error getting session: $e');
      return null;
    }
  }

  /// Get user's interview sessions
  Future<List<Map<String, dynamic>>> getUserSessions(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_sessionsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting user sessions: $e');
      return [];
    }
  }
}
