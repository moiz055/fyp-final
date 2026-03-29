import 'package:flutter/material.dart';
import '../../controllers/interview_controller.dart';
import '../../services/interview_firestore_service.dart';

class InterviewSummaryScreen extends StatefulWidget {
  final InterviewController controller;

  const InterviewSummaryScreen({super.key, required this.controller});

  @override
  State<InterviewSummaryScreen> createState() => _InterviewSummaryScreenState();
}

class _InterviewSummaryScreenState extends State<InterviewSummaryScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _answers = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    try {
      final answers = await InterviewFirestoreService.instance.getSessionAnswers(
        widget.controller.currentSessionId!,
      );
      setState(() {
        _answers = answers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading results: $e';
        _isLoading = false;
      });
    }
  }

  double _calculateAverageScore() {
    if (_answers.isEmpty) return 0.0;
    double total = 0.0;
    int validScoreCount = 0;
    
    for (var answer in _answers) {
      final score = answer['score'];
      if (score != null) {
        if (score is int) {
          total += score.toDouble();
          validScoreCount++;
        } else if (score is double) {
          total += score;
          validScoreCount++;
        } else if (score is num) {
          total += score.toDouble();
          validScoreCount++;
        }
      }
    }
    
    // Only divide by valid scores (exclude AI unavailable cases)
    if (validScoreCount == 0) return 0.0;
    return total / validScoreCount;
  }

  Color _getScoreColor(double? score) {
    if (score == null) return Colors.grey;
    if (score >= 8.0) return Colors.green;
    if (score >= 5.0) return Colors.orange;
    return Colors.red;
  }

  String _getScoreText(double? score) {
    if (score == null) return 'N/A';
    return score.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final averageScore = _calculateAverageScore();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF5F7FA),
              Color(0xFFE8EEF7),
              Color(0xFFF0F4FF),
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF0A0F2E),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/home',
                              (route) => false,
                            ),
                            child: const Text('Go Home'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // Header
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Text(
                                'Interview Complete!',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0A0F2E),
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Average score card
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      'Average Score',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF5A607D),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${averageScore.toStringAsFixed(1)}/10',
                                      style: TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.bold,
                                        color: _getScoreColor(averageScore),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${_answers.length} questions answered',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF5A607D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Questions and answers list
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: _answers.length,
                            itemBuilder: (context, index) {
                              final answer = _answers[index];
                              final questionNum = index + 1;
                              final scoreValue = answer['score'];
                              final double? score;
                              if (scoreValue == null) {
                                score = null;
                              } else if (scoreValue is int) {
                                score = scoreValue.toDouble();
                              } else if (scoreValue is double) {
                                score = scoreValue;
                              } else if (scoreValue is num) {
                                score = scoreValue.toDouble();
                              } else {
                                score = null;
                              }

                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  title: Row(
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: _getScoreColor(score).withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$questionNum',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: _getScoreColor(score),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          answer['questionText'] ?? 'Question $questionNum',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF0A0F2E),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getScoreColor(score).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          score != null ? '${_getScoreText(score)}/10' : 'N/A',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: _getScoreColor(score),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Your answer
                                          const Text(
                                            'Your Answer:',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF0A0F2E),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              answer['userAnswer'] ?? 'No answer provided',
                                              style: const TextStyle(
                                                color: Color(0xFF5A607D),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 16),

                                          // Feedback
                                          if (answer['feedback'] != null) ...[
                                            const Text(
                                              'Feedback:',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF0A0F2E),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              answer['feedback'],
                                              style: const TextStyle(
                                                color: Color(0xFF5A607D),
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                          ],

                                          // Strengths
                                          if (answer['strengths'] != null &&
                                              (answer['strengths'] as List).isNotEmpty) ...[
                                            const Text(
                                              'Strengths:',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: Colors.green,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            ...(answer['strengths'] as List).map((strength) => Padding(
                                                  padding: const EdgeInsets.only(bottom: 4),
                                                  child: Row(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      const Text('• ',
                                                          style: TextStyle(color: Colors.green)),
                                                      Expanded(
                                                        child: Text(
                                                          strength,
                                                          style: const TextStyle(
                                                            color: Color(0xFF5A607D),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )),
                                            const SizedBox(height: 16),
                                          ],

                                          // Areas for improvement
                                          if (answer['improvements'] != null &&
                                              (answer['improvements'] as List).isNotEmpty) ...[
                                            const Text(
                                              'Areas for Improvement:',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: Colors.orange,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            ...(answer['improvements'] as List)
                                                .map((improvement) => Padding(
                                                      padding: const EdgeInsets.only(bottom: 4),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment.start,
                                                        children: [
                                                          const Text('• ',
                                                              style:
                                                                  TextStyle(color: Colors.orange)),
                                                          Expanded(
                                                            child: Text(
                                                              improvement,
                                                              style: const TextStyle(
                                                                color: Color(0xFF5A607D),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),

                        // Action buttons
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      '/interview-prep',
                                      (route) => false,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFB3E5FC),
                                    foregroundColor: const Color(0xFF0A0F2E),
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Start New Interview',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    '/home',
                                    (route) => false,
                                  );
                                },
                                child: const Text(
                                  'Go to Home',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF5A607D),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
