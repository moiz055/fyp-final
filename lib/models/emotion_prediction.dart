class EmotionPrediction {
  final bool success;
  final String? emotion;
  final double? confidence;
  final Map<String, double>? allProbabilities;
  final Map<String, dynamic>? faceBox;
  final int frameIndex;
  final DateTime timestamp;
  final String? errorMessage;

  EmotionPrediction({
    required this.success,
    this.emotion,
    this.confidence,
    this.allProbabilities,
    this.faceBox,
    required this.frameIndex,
    required this.timestamp,
    this.errorMessage,
  });

  factory EmotionPrediction.fromJson(
      Map<String, dynamic> json, int frameIndex) {
    if (json['success'] == true) {
      return EmotionPrediction(
        success: true,
        emotion: json['emotion'] as String?,
        confidence: (json['confidence'] as num?)?.toDouble(),
        allProbabilities: json['all_probabilities'] != null
            ? Map<String, double>.from((json['all_probabilities'] as Map).map(
                (key, value) => MapEntry(key, (value as num).toDouble())))
            : null,
        faceBox: json['face_box'] as Map<String, dynamic>?,
        frameIndex: frameIndex,
        timestamp: DateTime.now(),
      );
    } else {
      return EmotionPrediction(
        success: false,
        frameIndex: frameIndex,
        timestamp: DateTime.now(),
        errorMessage: json['error'] ?? 'Unknown error from server',
      );
    }
  }

  factory EmotionPrediction.error(int frameIndex, String message) {
    return EmotionPrediction(
      success: false,
      frameIndex: frameIndex,
      timestamp: DateTime.now(),
      errorMessage: message,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'frameIndex': frameIndex,
      'emotion': emotion,
      'confidence': confidence,
      'allProbabilities': allProbabilities,
      'faceBox': faceBox,
      'createdAt': timestamp.toIso8601String(),
      'apiSuccess': success,
      'errorMessage': errorMessage,
      'source': 'fastapi_emotion_model',
    };
  }
}