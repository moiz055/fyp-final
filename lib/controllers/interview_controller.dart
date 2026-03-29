import 'package:flutter/material.dart';
import '../models/interview_qa.dart';
import '../models/gemini_eval_result.dart';
import '../data/questions_repository.dart';
import '../services/gemini_service.dart';
import '../services/interview_firestore_service.dart';

/// Result of submitting an answer
class SubmitAnswerResult {
  final bool success;
  final String? warningMessage;
  
  SubmitAnswerResult({required this.success, this.warningMessage});
}

/// Controller for managing interview session state
class InterviewController extends ChangeNotifier {
  // Selected values from prep screen
  String? selectedPosition;
  String? selectedDifficulty;

  // Current session
  String? currentSessionId;
  List<InterviewQA> selectedQuestions = [];
  int currentIndex = 0;

  // Loading states
  bool isLoadingQuestions = false;
  bool isSubmitting = false;
  String? error;

  // Answer data
  final Map<int, String> userAnswers = {};
  final Map<int, GeminiEvalResult> evaluations = {};

  /// Set prep screen selections
  void setPreferences(String position, String difficulty) {
    selectedPosition = position;
    selectedDifficulty = difficulty;
    notifyListeners();
  }

  /// Load questions and create session
  Future<bool> startInterview(String userId) async {
    if (selectedPosition == null || selectedDifficulty == null) {
      error = 'Please select position and difficulty';
      notifyListeners();
      return false;
    }

    isLoadingQuestions = true;
    error = null;
    notifyListeners();

    try {
      // Load all questions from CSV
      final allQuestions = await QuestionsRepository.instance.loadAll();

      if (allQuestions.isEmpty) {
        error = 'No questions available in dataset';
        isLoadingQuestions = false;
        notifyListeners();
        return false;
      }

      // Determine question count based on difficulty
      int questionCount;
      if (selectedDifficulty == 'Easy') {
        questionCount = 3 + (allQuestions.length > 100 ? 2 : 0); // 3-5
      } else if (selectedDifficulty == 'Medium') {
        questionCount = 6 + (allQuestions.length > 200 ? 1 : 0); // 6-7
      } else {
        // Hard: Let Gemini decide between 8-12
        questionCount = await GeminiService.instance.pickHardQuestionCount();
      }

      // Filter by difficulty
      final filtered = QuestionsRepository.instance.filterByDifficulty(
        allQuestions,
        selectedDifficulty!,
      );

      if (filtered.isEmpty) {
        error = 'No questions found for ${selectedDifficulty} difficulty';
        isLoadingQuestions = false;
        notifyListeners();
        return false;
      }

      // Sample random unique questions
      selectedQuestions = QuestionsRepository.instance.sampleRandomUnique(
        filtered,
        questionCount,
      );

      if (selectedQuestions.isEmpty) {
        error = 'Failed to select questions';
        isLoadingQuestions = false;
        notifyListeners();
        return false;
      }

      // Create session in Firestore
      currentSessionId = await InterviewFirestoreService.instance.createSession(
        userId: userId,
        position: selectedPosition!,
        difficulty: selectedDifficulty!,
        selectedQuestions: selectedQuestions,
      );

      currentIndex = 0;
      userAnswers.clear();
      evaluations.clear();

      isLoadingQuestions = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Failed to start interview: $e';
      isLoadingQuestions = false;
      notifyListeners();
      return false;
    }
  }

  /// Submit current question's answer
  Future<SubmitAnswerResult> submitAnswer(String answer) async {
    if (currentSessionId == null || currentIndex >= selectedQuestions.length) {
      return SubmitAnswerResult(success: false);
    }

    isSubmitting = true;
    error = null;
    notifyListeners();

    try {
      final question = selectedQuestions[currentIndex];

      // STEP 1: Always write user answer to Firestore first (without eval)
      debugPrint('💾 Saving user answer to Firestore...');
      await InterviewFirestoreService.instance.submitAnswer(
        sessionId: currentSessionId!,
        index: currentIndex,
        userAnswer: answer,
        eval: null, // No evaluation yet
      );

      // STEP 2: Try Gemini evaluation with retry logic
      GeminiEvalResult eval;
      String? warningMessage;
      
      try {
        debugPrint('🤖 Requesting AI evaluation...');
        eval = await GeminiService.instance.evaluateAnswer(
          question: question.question,
          correctAnswer: question.answer,
          userAnswer: answer,
          position: selectedPosition!,
          difficulty: selectedDifficulty!,
        );
        debugPrint('✅ AI evaluation successful');
      } on GeminiUnavailableException catch (e) {
        // AI service unavailable - use fallback
        debugPrint('⚠️ AI unavailable: $e');
        eval = GeminiEvalResult.unavailable();
        warningMessage = 'AI feedback is busy, saved your answer.';
      } catch (e) {
        // Unexpected error - use fallback
        debugPrint('❌ Unexpected error during evaluation: $e');
        eval = GeminiEvalResult.unavailable();
        warningMessage = 'AI feedback is busy, saved your answer.';
      }

      // STEP 3: Update Firestore with evaluation (real or fallback)
      debugPrint('💾 Updating Firestore with evaluation...');
      await InterviewFirestoreService.instance.submitAnswer(
        sessionId: currentSessionId!,
        index: currentIndex,
        userAnswer: answer,
        eval: eval,
      );

      // STEP 4: Store locally
      userAnswers[currentIndex] = answer;
      evaluations[currentIndex] = eval;

      isSubmitting = false;
      notifyListeners();
      
      return SubmitAnswerResult(
        success: true,
        warningMessage: warningMessage,
      );
    } catch (e) {
      // Critical error (e.g., Firestore failure)
      debugPrint('❌ Critical error in submitAnswer: $e');
      error = 'Failed to submit answer: $e';
      isSubmitting = false;
      notifyListeners();
      return SubmitAnswerResult(success: false);
    }
  }

  /// Move to next question
  void nextQuestion() {
    if (currentIndex < selectedQuestions.length - 1) {
      currentIndex++;
      notifyListeners();
    }
  }

  /// Check if on last question
  bool get isLastQuestion => currentIndex >= selectedQuestions.length - 1;

  /// Get current question
  InterviewQA? get currentQuestion {
    if (currentIndex < selectedQuestions.length) {
      return selectedQuestions[currentIndex];
    }
    return null;
  }

  /// Calculate average score (excludes null scores from AI unavailability)
  double get averageScore {
    if (evaluations.isEmpty) return 0.0;
    
    // Filter out null scores (AI unavailable cases)
    final validScores = evaluations.values
        .where((eval) => eval.score != null)
        .map((eval) => eval.score!)
        .toList();
    
    if (validScores.isEmpty) return 0.0;
    
    final total = validScores.fold<int>(0, (sum, score) => sum + score);
    return total / validScores.length;
  }

  /// Complete the interview session
  Future<void> completeInterview() async {
    if (currentSessionId != null) {
      try {
        await InterviewFirestoreService.instance.completeSession(currentSessionId!);
      } catch (e) {
        print('Error completing interview: $e');
      }
    }
  }

  /// Reset controller for new interview
  void reset() {
    selectedPosition = null;
    selectedDifficulty = null;
    currentSessionId = null;
    selectedQuestions = [];
    currentIndex = 0;
    userAnswers.clear();
    evaluations.clear();
    error = null;
    notifyListeners();
  }
}
