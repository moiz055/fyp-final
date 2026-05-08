class EmotionSessionSummary {
  final String dominantEmotion;
  final String dominantEmotionByPeak;
  final double highestConfidence;
  final double averageConfidence;
  final int confidenceLevel;
  final int totalFrames;
  final Map<String, int> emotionCounts;
  final Map<String, double> confidenceByEmotion;

  EmotionSessionSummary({
    required this.dominantEmotion,
    required this.dominantEmotionByPeak,
    required this.highestConfidence,
    required this.averageConfidence,
    required this.confidenceLevel,
    required this.totalFrames,
    required this.emotionCounts,
    required this.confidenceByEmotion,
  });

  Map<String, dynamic> toMap() {
    return {
      'dominantEmotion': dominantEmotion,
      'dominantEmotionByPeak': dominantEmotionByPeak,
      'highestConfidence': highestConfidence,
      'averageConfidence': averageConfidence,
      'confidenceLevel': confidenceLevel,
      'totalFrames': totalFrames,
      'emotionCounts': emotionCounts,
      'confidenceByEmotion': confidenceByEmotion,
    };
  }

  factory EmotionSessionSummary.fromMap(Map<String, dynamic> map) {
    return EmotionSessionSummary(
      dominantEmotion: map['dominantEmotion'] ?? 'Unknown',
      dominantEmotionByPeak: map['dominantEmotionByPeak'] ?? 'Unknown',
      highestConfidence: (map['highestConfidence'] as num?)?.toDouble() ?? 0.0,
      averageConfidence: (map['averageConfidence'] as num?)?.toDouble() ?? 0.0,
      confidenceLevel: (map['confidenceLevel'] as num?)?.toInt() ?? 0,
      totalFrames: (map['totalFrames'] as num?)?.toInt() ?? 0,
      emotionCounts: Map<String, int>.from(map['emotionCounts'] ?? {}),
      confidenceByEmotion: Map<String, double>.from(
          (map['confidenceByEmotion'] ?? {})
              .map((key, value) => MapEntry(key, (value as num).toDouble()))),
    );
  }
}