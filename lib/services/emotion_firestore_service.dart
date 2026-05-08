import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/emotion_prediction.dart';
import '../models/emotion_session_summary.dart';

class EmotionFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveFramePrediction(
    String sessionId,
    String frameId,
    EmotionPrediction prediction, {
    int? questionIndex,
    String? interviewPosition,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      
      Map<String, dynamic> data = prediction.toMap();
      data['sessionId'] = sessionId;
      if (userId != null) data['userId'] = userId;
      if (questionIndex != null) data['questionIndex'] = questionIndex;
      if (interviewPosition != null) data['interviewPosition'] = interviewPosition;
      
      // Save locally to session subcollection
      await _db
          .collection('interview_sessions')
          .doc(sessionId)
          .collection('emotion_frames')
          .doc(frameId)
          .set(data);

      // Save globally for analytics/history
      await _db
          .collection('interview_emotion_frames')
          .doc(frameId)
          .set(data);
          
    } catch (e) {
      // Intentionally swallow to not crash the interview app
      print("Firestore Write Failed for frame $frameId: $e");
    }
  }

  Future<void> aggregateAndSaveSummary(String sessionId) async {
    try {
      final framesSnap = await _db
          .collection('interview_sessions')
          .doc(sessionId)
          .collection('emotion_frames')
          .get();

      if (framesSnap.docs.isEmpty) {
        return; // No valid frames, exit
      }

      int totalFrames = framesSnap.docs.length;
      int successfulFrames = 0;
      int failedFrames = 0;

      Map<String, int> emotionCounts = {};
      Map<String, double> emotionConfidenceSum = {};
      
      double highestConfidence = 0.0;
      double totalConfidence = 0.0;

      for (var doc in framesSnap.docs) {
        final data = doc.data();
        if (data['apiSuccess'] != true) {
          failedFrames++;
          continue;
        }

        successfulFrames++;
        final emotion = data['emotion'] as String?;
        final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;

        if (emotion == null) continue;

        totalConfidence += confidence;

        // Tally emotion occurrences
        emotionCounts[emotion] = (emotionCounts[emotion] ?? 0) + 1;
        emotionConfidenceSum[emotion] =
            (emotionConfidenceSum[emotion] ?? 0.0) + confidence;

        // Check for peak
        if (confidence > highestConfidence) {
          highestConfidence = confidence;
        }
      }

      if (successfulFrames == 0) {
        // No valid data
        await _db.collection('interview_sessions').doc(sessionId).set({
          'confidenceLevel': 0,
          'dominantEmotion': 'Not available',
          'emotionFrameCount': 0,
          'emotionResultReady': true,
          'emotionResultUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return;
      }

      double averageConfidence = totalConfidence / successfulFrames;

      String finalDominantEmotion = 'neutral';
      double highestStrength = -1.0;

      // new strength logic: emotionStrength = emotionCountRatio * 0.5 + averageEmotionConfidence * 0.5
      emotionCounts.forEach((emotion, count) {
        double emotionCountRatio = count / successfulFrames;
        double averageEmotionConfidence = emotionConfidenceSum[emotion]! / count;
        double strength = emotionCountRatio * 0.5 + averageEmotionConfidence * 0.5;

        if (strength > highestStrength) {
          highestStrength = strength;
          finalDominantEmotion = emotion;
        }
      });

      int confidenceLevel = ((highestConfidence * 0.6 + averageConfidence * 0.4) * 100).round();

      Map<String, dynamic> emotionSummaryDict = {
        'successfulFrames': successfulFrames,
        'failedFrames': failedFrames,
        'totalFrames': totalFrames,
        'generatedAt': DateTime.now().toIso8601String(),
        'source': 'fastapi_emotion_model',
        'dominantEmotion': finalDominantEmotion,
        'highestConfidence': highestConfidence,
        'averageConfidence': averageConfidence,
        'confidenceLevel': confidenceLevel,
        'emotionCounts': emotionCounts,
      };

      await _db.collection('interview_sessions').doc(sessionId).set({
        'emotionSummary': emotionSummaryDict,
        'confidenceLevel': confidenceLevel,
        'dominantEmotion': finalDominantEmotion,
        'emotionFrameCount': totalFrames,
        'emotionResultReady': true,
        'emotionResultUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Also create top-level result collection
      final userId = _auth.currentUser?.uid;
      await _db.collection('interview_results').doc(sessionId).set({
        'sessionId': sessionId,
        if (userId != null) 'userId': userId,
        'emotionSummary': emotionSummaryDict,
        'confidenceLevel': confidenceLevel,
        'dominantEmotion': finalDominantEmotion,
        'totalEmotionFrames': totalFrames,
        'createdAt': FieldValue.serverTimestamp(),
        'source': 'fastapi_emotion_model',
      }, SetOptions(merge: true));

    } catch (e) {
      print("Failed generating emotion summary aggregating frames: $e");
    }
  }
}
