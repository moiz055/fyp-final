import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    color: const Color(0xFF0A0F2E),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'Result',//screen title
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0A0F2E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for back button
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                  children: [
                    const SizedBox(height: 12),

                    // Intro Text
                      const Text(
                        'Your results are here!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0A0F2E),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Summary Statistics Row
                      Container( // Summary Card box
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey[300]!,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Correct
                            Expanded(
                              child: Column(
                                children: [
                                  const Text(
                                    'correct',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF0A0F2E),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(//check icon for correct answers
                                      Icons.check,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    '3 / 5',//number of correct answers
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0A0F2E),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Divider of correct and skipped
                            Container(
                              height: 80,
                              width: 1,
                              color: Colors.grey[300],
                            ),

                            // Skipped
                            Expanded(
                              child: Column(
                                children: [
                                  const Text(
                                    'skipped',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF0A0F2E),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.grey[400]!,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    '1 / 5',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0A0F2E),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Divider
                            Container(
                              height: 80,
                              width: 1,
                              color: Colors.grey[300],
                            ),

                            // Wrong
                            Expanded(
                              child: Column(
                                children: [
                                  const Text(
                                    'wrong',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF0A0F2E),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    '1 / 5',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0A0F2E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Skills Evaluation Section
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Skills Evaluation',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0A0F2E),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Confidence
                      const SkillProgressBar(
                        label: 'Confidence',
                        progress: 0.70,
                      ),
                      const SizedBox(height: 12),

                      // Technical Skills
                      const SkillProgressBar(
                        label: 'Accuracy',
                        progress: 0.6,
                      ),
                      const SizedBox(height: 12),

                      // Communication Skills
                      const SkillProgressBar(
                        label: 'Relevance',
                        progress: 0.8,
                      ),
                      const SizedBox(height: 16),//space between progress bars and buttons

                      // Primary Action Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB3E5FC),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Restart Interview',
                            style: TextStyle(
                              color: Color(0xFF0A0F2E),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Secondary Navigation Text
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/home');
                        },
                        child: const Text(
                          'Back To Home',
                          style: TextStyle(
                            color: Color(0xFF0A0F2E),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class SkillProgressBar extends StatelessWidget {
  final String label;
  final double progress;

  const SkillProgressBar({
    super.key,
    required this.label,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0A0F2E),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect( //rounded progress bar style
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,// height of progress bar
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(
              Color(0xFF0A0F2E),
            ),
          ),
        ),
      ],
    );
  }
}
