import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import 'dart:math';
import '../models/interview_qa.dart';

/// Repository for managing interview questions data from CSV
class QuestionsRepository {
  // Singleton pattern
  QuestionsRepository._();
  static final QuestionsRepository instance = QuestionsRepository._();

  // Cache the loaded questions
  List<InterviewQA>? _cachedQuestions;

  /// Load all interview questions from CSV file
  /// Returns cached data if already loaded
  Future<List<InterviewQA>> loadAll() async {
    // Return cached data if available
    if (_cachedQuestions != null) {
      return _cachedQuestions!;
    }

    try {
      // Load CSV file from assets
      final csvString = await rootBundle.loadString(
        'assets/data/interview_questions_2000.csv',
      );

      // Parse CSV with shouldParseNumbers set to false to keep everything as strings
      final List<List<dynamic>> csvTable = const CsvToListConverter(
        shouldParseNumbers: false,
        eol: '\n',
      ).convert(csvString);

      // Skip header row and parse each row into InterviewQA objects
      final List<InterviewQA> questions = [];
      
      for (int i = 1; i < csvTable.length; i++) {
        final row = csvTable[i];
        
        // Skip empty rows
        if (row.isEmpty || row.every((cell) => cell.toString().trim().isEmpty)) {
          continue;
        }

        try {
          final question = InterviewQA.fromCsvRow(row);
          questions.add(question);
        } catch (e) {
          // Log error but continue processing other rows
          print('Error parsing row $i: $e');
        }
      }

      // Cache the results
      _cachedQuestions = questions;
      return questions;
    } catch (e) {
      print('Error loading CSV file: $e');
      rethrow;
    }
  }

  /// Search questions by query string (case-insensitive)
  /// Searches in both question and answer fields
  List<InterviewQA> search(List<InterviewQA> all, String query) {
    if (query.trim().isEmpty) {
      return all;
    }

    final lowerQuery = query.toLowerCase().trim();
    
    return all.where((qa) {
      final questionMatch = qa.question.toLowerCase().contains(lowerQuery);
      final answerMatch = qa.answer.toLowerCase().contains(lowerQuery);
      return questionMatch || answerMatch;
    }).toList();
  }

  /// Filter questions by category and/or difficulty
  /// Pass null or empty string to skip that filter
  List<InterviewQA> filter(
    List<InterviewQA> all, {
    String? category,
    String? difficulty,
  }) {
    List<InterviewQA> filtered = all;

    // Filter by category if provided
    if (category != null && category.trim().isNotEmpty) {
      final lowerCategory = category.toLowerCase().trim();
      filtered = filtered.where((qa) {
        return qa.category.toLowerCase() == lowerCategory;
      }).toList();
    }

    // Filter by difficulty if provided
    if (difficulty != null && difficulty.trim().isNotEmpty) {
      final lowerDifficulty = difficulty.toLowerCase().trim();
      filtered = filtered.where((qa) {
        return qa.difficulty.toLowerCase() == lowerDifficulty;
      }).toList();
    }

    return filtered;
  }

  /// Get unique categories from all questions
  List<String> getCategories(List<InterviewQA> all) {
    final categories = all.map((qa) => qa.category).toSet().toList();
    categories.sort();
    return categories;
  }

  /// Get unique difficulty levels from all questions
  List<String> getDifficulties(List<InterviewQA> all) {
    final difficulties = all.map((qa) => qa.difficulty).toSet().toList();
    difficulties.sort();
    return difficulties;
  }

  /// Clear cached data (useful for testing or refresh)
  void clearCache() {
    _cachedQuestions = null;
  }

  /// Filter questions by difficulty only
  List<InterviewQA> filterByDifficulty(List<InterviewQA> all, String difficulty) {
    if (difficulty.trim().isEmpty) {
      return all;
    }

    final lowerDifficulty = difficulty.toLowerCase().trim();
    return all.where((qa) {
      return qa.difficulty.toLowerCase() == lowerDifficulty;
    }).toList();
  }

  /// Sample N random unique questions from the list
  /// Returns up to N questions without duplicates
  List<InterviewQA> sampleRandomUnique(List<InterviewQA> list, int n) {
    if (list.isEmpty) return [];
    if (n >= list.length) return List.from(list)..shuffle();

    final random = Random();
    final shuffled = List<InterviewQA>.from(list);
    
    // Fisher-Yates shuffle algorithm for first n elements
    for (int i = 0; i < n; i++) {
      final j = i + random.nextInt(shuffled.length - i);
      final temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }

    return shuffled.take(n).toList();
  }
}
