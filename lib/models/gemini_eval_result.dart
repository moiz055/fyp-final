/// Model class for Gemini evaluation result
class GeminiEvalResult {
  final int? score; // 0 to 10, null if AI unavailable
  final String feedback;
  final List<String> strengths;
  final List<String> improvements;

  GeminiEvalResult({
    required this.score,
    required this.feedback,
    required this.strengths,
    required this.improvements,
  });

  /// Create from JSON with fallback defaults
  factory GeminiEvalResult.fromJson(Map<String, dynamic> json) {
    return GeminiEvalResult(
      score: (json['score'] as num?)?.toInt().clamp(0, 10),
      feedback: json['feedback']?.toString().trim() ?? 'No feedback provided',
      strengths: (json['strengths'] as List?)
              ?.map((e) => e.toString().trim())
              .where((s) => s.isNotEmpty)
              .take(3)
              .toList() ??
          [],
      improvements: (json['improvements'] as List?)
              ?.map((e) => e.toString().trim())
              .where((s) => s.isNotEmpty)
              .take(3)
              .toList() ??
          [],
    );
  }

  /// Convert to JSON for Firestore storage
  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'feedback': feedback,
      'strengths': strengths,
      'improvements': improvements,
    };
  }

  /// Default fallback result for errors
  factory GeminiEvalResult.defaultResult() {
    return GeminiEvalResult(
      score: 5,
      feedback: 'Unable to generate feedback at this time.',
      strengths: [],
      improvements: [],
    );
  }

  /// Fallback when AI service is unavailable
  factory GeminiEvalResult.unavailable() {
    return GeminiEvalResult(
      score: null,
      feedback: 'Feedback service unavailable right now, your answer is saved.',
      strengths: [],
      improvements: [],
    );
  }
}
