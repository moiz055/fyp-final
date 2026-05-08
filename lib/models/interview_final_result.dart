class InterviewFinalResult {
  final String sessionId;
  final String? userId;
  final String? position;
  final int totalQuestions;
  final int attemptedQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int skippedQuestions;
  final double? overallAccuracy;
  final double? overallRelevance;
  final int? confidenceLevel;
  final String? dominantEmotion;
  final int? overallScore;
  final String performanceLabel;
  final Map<String, dynamic>? emotionSummary;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool resultReady;

  InterviewFinalResult({
    required this.sessionId,
    this.userId,
    this.position,
    required this.totalQuestions,
    required this.attemptedQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.skippedQuestions,
    this.overallAccuracy,
    this.overallRelevance,
    this.confidenceLevel,
    this.dominantEmotion,
    this.overallScore,
    required this.performanceLabel,
    this.emotionSummary,
    this.createdAt,
    this.updatedAt,
    this.resultReady = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      if (userId != null) 'userId': userId,
      if (position != null) 'position': position,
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
      if (emotionSummary != null) 'emotionSummary': emotionSummary,
      if (createdAt != null) 'createdAt': createdAt?.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toIso8601String(),
      'resultReady': resultReady,
      'source': 'flutter_result_screen',
    };
  }
}
