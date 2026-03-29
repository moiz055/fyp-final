/// Model class representing an interview question and answer from CSV data
class InterviewQA {
  final int id;
  final String category;
  final String question;
  final String answer;
  final String difficulty;

  InterviewQA({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    required this.difficulty,
  });

  /// Factory constructor to create InterviewQA from a CSV row
  /// Expected row format: [ID, Category, Question, Answer, Difficulty]
  factory InterviewQA.fromCsvRow(List<dynamic> row) {
    if (row.length < 5) {
      throw ArgumentError('CSV row must have at least 5 columns');
    }

    return InterviewQA(
      id: int.tryParse(row[0].toString().trim()) ?? 0,
      category: row[1].toString().trim(),
      question: row[2].toString().trim(),
      answer: row[3].toString().trim(),
      difficulty: row[4].toString().trim(),
    );
  }

  /// Convert to JSON map (useful for debugging or storage)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'question': question,
      'answer': answer,
      'difficulty': difficulty,
    };
  }

  @override
  String toString() {
    return 'InterviewQA(id: $id, category: $category, difficulty: $difficulty)';
  }
}
