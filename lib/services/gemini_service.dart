import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/gemini_eval_result.dart';

/// Custom exception for Gemini unavailability
class GeminiUnavailableException implements Exception {
  final String message;
  GeminiUnavailableException(this.message);
  
  @override
  String toString() => 'GeminiUnavailableException: $message';
}

/// Service for interacting with Google Gemini AI
class GeminiService {
  // Singleton pattern
  GeminiService._();
  static final GeminiService instance = GeminiService._();

  // TODO: Replace with your actual Gemini API key or load from environment
  static const String _apiKey = '[GCP_API_KEY]';//api key

  late final GenerativeModel _model;
  bool _initialized = false;

  // Retry configuration
  static const int _maxRetries = 4;
  static const int _requestTimeoutSeconds = 20;
  static const List<int> _retryDelays = [1, 2, 4, 8]; // seconds

  /// Initialize the Gemini model
  void initialize() {
    if (_initialized) return;
    
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 1000,
      ),
    );
    _initialized = true;
  }

  /// Retry helper with exponential backoff for transient errors
  Future<T> _retry<T>(Future<T> Function() fn) async {
    int attempt = 0;
    
    while (attempt < _maxRetries) {
      try {
        // Wrap in timeout
        return await fn().timeout(
          Duration(seconds: _requestTimeoutSeconds),
          onTimeout: () {
            throw TimeoutException('Request timed out after $_requestTimeoutSeconds seconds');
          },
        );
      } catch (e) {
        attempt++;
        
        // Check if error is transient and retryable
        final isRetryable = _isTransientError(e);
        final isLastAttempt = attempt >= _maxRetries;
        
        if (!isRetryable || isLastAttempt) {
          // Log and throw custom exception
          debugPrint('❌ Gemini API failed after $attempt attempts: $e');
          throw GeminiUnavailableException(
            'AI service unavailable: ${_getErrorMessage(e)}'
          );
        }
        
        // Log retry attempt
        final delay = _retryDelays[attempt - 1];
        debugPrint('⚠️ Gemini API error (attempt $attempt/$_maxRetries): $e');
        debugPrint('🔄 Retrying in ${delay}s...');
        
        // Wait before retry
        await Future.delayed(Duration(seconds: delay));
      }
    }
    
    throw GeminiUnavailableException('Max retries exceeded');
  }

  /// Check if error is transient and should be retried
  bool _isTransientError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    // Check for HTTP 503, 429
    if (errorString.contains('503') || errorString.contains('service unavailable')) {
      return true;
    }
    if (errorString.contains('429') || errorString.contains('too many requests')) {
      return true;
    }
    if (errorString.contains('rate limit')) {
      return true;
    }
    
    // Check for network timeouts
    if (error is TimeoutException) {
      return true;
    }
    
    // Check for UNAVAILABLE status
    if (errorString.contains('unavailable')) {
      return true;
    }
    
    // Check for high demand message
    if (errorString.contains('high demand') || errorString.contains('experiencing high')) {
      return true;
    }
    
    return false;
  }

  /// Extract readable error message
  String _getErrorMessage(dynamic error) {
    final errorString = error.toString();
    
    if (errorString.contains('503')) {
      return 'Service temporarily unavailable (503)';
    }
    if (errorString.contains('429')) {
      return 'Rate limit exceeded (429)';
    }
    if (error is TimeoutException) {
      return 'Request timeout';
    }
    if (errorString.contains('high demand')) {
      return 'Model experiencing high demand';
    }
    
    return 'Service error';
  }

  /// Pick number of questions for Hard difficulty (between 8 and 12)
  Future<int> pickHardQuestionCount() async {
    initialize();

    const prompt = '''
Return a single integer between 8 and 12 inclusive as plain JSON: {"count": N}
No extra text. No explanations. Just the JSON.
''';

    try {
      return await _retry<int>(() async {
        final response = await _model.generateContent([Content.text(prompt)]);
        final text = response.text?.trim() ?? '';

        // Try to parse JSON
        final jsonMatch = RegExp(r'\{[^}]*\}').firstMatch(text);
        if (jsonMatch != null) {
          final jsonStr = jsonMatch.group(0)!;
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          final count = (json['count'] as num?)?.toInt() ?? 10;
          return count.clamp(8, 12);
        }

        // Fallback: try to find any number between 8-12
        final numberMatch = RegExp(r'\b(8|9|10|11|12)\b').firstMatch(text);
        if (numberMatch != null) {
          return int.parse(numberMatch.group(0)!);
        }

        // Default fallback
        return 10;
      });
    } on GeminiUnavailableException {
      // AI unavailable, use safe default
      debugPrint('⚠️ Gemini unavailable for question count, using default: 10');
      return 10;
    } catch (e) {
      debugPrint('❌ Unexpected error in pickHardQuestionCount: $e');
      return 10; // Safe default
    }
  }

  /// Evaluate user's answer against correct answer
  Future<GeminiEvalResult> evaluateAnswer({
    required String question,
    required String correctAnswer,
    required String userAnswer,
    required String position,
    required String difficulty,
  }) async {
    initialize();

    final prompt = '''
You are evaluating an interview answer for a $position position at $difficulty difficulty level.

Question: $question

Correct Answer (ground truth reference):
$correctAnswer

User's Answer:
$userAnswer

Evaluate the user's answer compared to the correct answer.

Return ONLY strict JSON with these exact keys:
{
  "score": <integer 0 to 10>,
  "feedback": "<max 3 lines of constructive feedback>",
  "strengths": ["<strength 1>", "<strength 2>", "<strength 3>"],
  "improvements": ["<improvement 1>", "<improvement 2>", "<improvement 3>"]
}

Rules:
- score must be an integer from 0 to 10
- feedback must be max 3 lines
- strengths and improvements must be arrays with max 3 items each
- No extra text outside the JSON
- Do not mention "the dataset" or "ground truth" in your response
''';

    // This method can throw GeminiUnavailableException
    // The caller must handle it
    return await _retry<GeminiEvalResult>(() async {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim() ?? '';

      // Extract JSON from response
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (jsonMatch != null) {
        final jsonStr = jsonMatch.group(0)!;
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        return GeminiEvalResult.fromJson(json);
      }

      // Fallback if no JSON found
      throw Exception('Failed to parse Gemini response');
    });
  }

  /// Generate dynamic questions based on selected position
  Future<String> generateQuestions({
    required String position,
    required String difficulty,
    int count = 5,
  }) async {
    initialize();

    final prompt = '''
Generate $count interview questions only for the selected position: $position.
Difficulty level: $difficulty.
Do not include unrelated questions (e.g., if mobile, no web questions).
Return ONLY valid JSON using this exact schema:
[
  {
    "questionText": "Question here?",
    "correctAnswer": "Detailed correct answer here.",
    "category": "Technical",
    "difficulty": "$difficulty"
  }
]
No markdown formatting like ```json.
No extra text.
''';

    return await _retry<String>(() async {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? '';
    });
  }
}
