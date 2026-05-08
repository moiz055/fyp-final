import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/interview_final_result.dart';

class InterviewResultService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<InterviewFinalResult?> generateAndSaveFinalResult(String sessionId) async {
    try {
      // Poll for NLP result
      Map<String, dynamic> sessionData = {};
      bool nlpReady = false;
      print('Waiting for NLP results (resultReady == true)...');
      for (int i = 0; i < 15; i++) {
        final sessionDoc = await _db.collection('interview_sessions').doc(sessionId).get();
        if (!sessionDoc.exists) return null;
        
        sessionData = sessionDoc.data()!;
        if (sessionData['resultReady'] == true && sessionData['overallAccuracy'] != null && sessionData['overallRelevance'] != null) {
          nlpReady = true;
          print('Firestore resultReady detected');
          break;
        }
        await Future.delayed(const Duration(seconds: 2));
      }

      if (!nlpReady) {
        print('Timeout waiting for NLP results to finish.');
      }

      final userId = sessionData['userId'] as String?;
      final position = sessionData['position'] as String?;

      // Fetch answers
      final answersSnap = await _db
          .collection('interview_sessions')
          .doc(sessionId)
          .collection('answers')
          .get();

      final answers = answersSnap.docs.map((d) => d.data()).toList();

      int correctAnswers = 0;
      int wrongAnswers = 0;
      int skippedQuestions = 0;
      double totalAccuracy = 0.0;
      double totalRelevance = 0.0;
      int evaluatedCount = 0;

      for (var answer in answers) {
        final userAnswer = answer['userAnswer'] as String?;
        final evalStatus = answer['evaluationStatus'] as String?;
        final status = answer['status'] as String?;
        final accScore = (answer['accuracyScore'] as num?)?.toDouble();
        final relScore = (answer['relevanceScore'] as num?)?.toDouble();
        final rawScore = (answer['score'] as num?)?.toDouble();

        if (userAnswer == null || userAnswer.trim().isEmpty || evalStatus == 'skipped' || status == 'skipped') {
          skippedQuestions++;
          continue;
        }

        bool isCorrect = false;
        if (accScore != null && accScore >= 60) {
          isCorrect = true;
        } else if (accScore != null && accScore >= 6 && accScore <= 10) {
          isCorrect = true;
        } else if (rawScore != null && rawScore >= 60) {
          isCorrect = true;
        } else if (rawScore != null && rawScore >= 6 && rawScore <= 10) {
          isCorrect = true;
        } else if (status == 'correct') {
          isCorrect = true;
        }

        if (isCorrect) {
          correctAnswers++;
        } else {
          wrongAnswers++;
        }

        if (accScore != null || relScore != null) {
          totalAccuracy += (accScore ?? 0.0);
          totalRelevance += (relScore ?? 0.0);
          evaluatedCount++;
        }
      }

      int totalQuestions = sessionData['totalQuestions'] ?? answers.length;
      if (totalQuestions == 0) totalQuestions = 1; // prevent divide by zero
      final attemptedQuestions = totalQuestions - skippedQuestions;

      double? overallAccuracy;
      if (sessionData['overallAccuracy'] != null) {
        overallAccuracy = (sessionData['overallAccuracy'] as num).toDouble();
        print('overallAccuracy loaded from session');
      } else if (evaluatedCount > 0) {
        overallAccuracy = totalAccuracy / evaluatedCount;
      }
      
      // Ensure percentage scale
      if (overallAccuracy != null) {
        if (overallAccuracy > 0 && overallAccuracy <= 1.0) {
            overallAccuracy *= 100.0;
        } else if (overallAccuracy > 1.0 && overallAccuracy <= 10.0) {
            overallAccuracy *= 10.0;
        }
      }

      double? overallRelevance;
      if (sessionData['overallRelevance'] != null) {
        overallRelevance = (sessionData['overallRelevance'] as num).toDouble();
        print('overallRelevance loaded from session');
      } else if (evaluatedCount > 0) {
        overallRelevance = totalRelevance / evaluatedCount;
      }
          
      // Ensure percentage scale
      if (overallRelevance != null) {
        if (overallRelevance > 0 && overallRelevance <= 1.0) {
            overallRelevance *= 100.0;
        } else if (overallRelevance > 1.0 && overallRelevance <= 10.0) {
            overallRelevance *= 10.0;
        }
      }

      // Confidence
      int? confidenceLevel;
      String? dominantEmotion;
      Map<String, dynamic>? emotionSummary;

      if (sessionData['confidenceLevel'] != null) {
        confidenceLevel = (sessionData['confidenceLevel'] as num).round();
      }
      if (sessionData['dominantEmotion'] != null) {
        dominantEmotion = sessionData['dominantEmotion'] as String?;
      }
      if (sessionData['emotionSummary'] != null) {
        emotionSummary = sessionData['emotionSummary'] as Map<String, dynamic>;
        if (confidenceLevel == null && emotionSummary['confidenceLevel'] != null) {
          confidenceLevel = (emotionSummary['confidenceLevel'] as num).round();
        }
        if (dominantEmotion == null && emotionSummary['dominantEmotion'] != null) {
          dominantEmotion = emotionSummary['dominantEmotion'] as String?;
        }
      }

      if (confidenceLevel == null) {
        // Compute from frames
        final framesSnap = await _db
            .collection('interview_sessions')
            .doc(sessionId)
            .collection('emotion_frames')
            .where('apiSuccess', isEqualTo: true)
            .get();

        if (framesSnap.docs.isNotEmpty) {
          double highestConf = 0.0;
          double totalConf = 0.0;
          Map<String, int> counts = {};

          for (var doc in framesSnap.docs) {
            final data = doc.data();
            final conf = (data['confidence'] as num?)?.toDouble() ?? 0.0;
            final emo = data['emotion'] as String?;
            totalConf += conf;
            if (conf > highestConf) highestConf = conf;
            if (emo != null) counts[emo] = (counts[emo] ?? 0) + 1;
          }
          double avgConf = totalConf / framesSnap.docs.length;
          confidenceLevel = ((highestConf * 0.6 + avgConf * 0.4) * 100).round();

          if (dominantEmotion == null && counts.isNotEmpty) {
            String bestEmo = 'neutral';
            int maxC = 0;
            counts.forEach((e, c) {
              if (c > maxC) {
                maxC = c;
                bestEmo = e;
              }
            });
            dominantEmotion = bestEmo;
          }
        }
      }

      int? overallScore;
      if (overallAccuracy != null && overallRelevance != null) {
        if (confidenceLevel != null) {
          overallScore = ((overallAccuracy * 0.45) + (overallRelevance * 0.35) + (confidenceLevel * 0.20)).round();
        } else {
          overallScore = ((overallAccuracy * 0.55) + (overallRelevance * 0.45)).round();
        }
      }

      String performanceLabel = 'Pending';
      if (overallScore != null) {
        if (overallScore >= 90) performanceLabel = 'Excellent';
        else if (overallScore >= 75) performanceLabel = 'Good';
        else if (overallScore >= 60) performanceLabel = 'Average';
        else performanceLabel = 'Needs Improvement';
      }

      final finalResult = InterviewFinalResult(
        sessionId: sessionId,
        userId: userId,
        position: position,
        totalQuestions: totalQuestions,
        attemptedQuestions: attemptedQuestions,
        correctAnswers: correctAnswers,
        wrongAnswers: wrongAnswers,
        skippedQuestions: skippedQuestions,
        overallAccuracy: overallAccuracy,
        overallRelevance: overallRelevance,
        confidenceLevel: confidenceLevel,
        dominantEmotion: dominantEmotion,
        overallScore: overallScore,
        performanceLabel: performanceLabel,
        emotionSummary: emotionSummary,
        createdAt: sessionData['createdAt'] != null ? (sessionData['createdAt'] as Timestamp).toDate() : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final docData = finalResult.toMap();
      docData['createdAt'] = FieldValue.serverTimestamp();
      docData['updatedAt'] = FieldValue.serverTimestamp();

      // 1. Save to top-level interview_results
      await _db.collection('interview_results').doc(sessionId).set(docData, SetOptions(merge: true));

      // 2. Update parent session document
      await _db.collection('interview_sessions').doc(sessionId).update({
        'finalResultReady': true,
        'finalResultUpdatedAt': FieldValue.serverTimestamp(),
        'totalQuestions': totalQuestions,
        'attemptedQuestions': attemptedQuestions,
        'correctAnswers': correctAnswers,
        'wrongAnswers': wrongAnswers,
        'skippedQuestions': skippedQuestions,
        'overallAccuracy': overallAccuracy,
        'overallRelevance': overallRelevance,
        'confidenceLevel': confidenceLevel,
        'dominantEmotion': dominantEmotion,
        'overallScore': overallScore,
        'performanceLabel': performanceLabel,
      });

      return finalResult;
    } catch (e) {
      print('Error generating final result: $e');
      return null;
    }
  }
}
