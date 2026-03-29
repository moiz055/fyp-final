import 'package:flutter/material.dart';
import 'ResultScreen.dart';

class FlutterInterviewScreen extends StatefulWidget {
  final String difficulty;
  final String position;

  const FlutterInterviewScreen({
    super.key,
    required this.difficulty,
    required this.position,
  });

  @override
  State<FlutterInterviewScreen> createState() => _FlutterInterviewScreenState();
}

class _FlutterInterviewScreenState extends State<FlutterInterviewScreen> {
  final TextEditingController _answerController = TextEditingController();
  int _currentQuestion = 0;
  String _timer = '00:00';
  bool _isPaused = false;

  String getCurrentQuestion() {
    List<String> questions;
    
    if (widget.position == 'Software Engineer') {
      if (widget.difficulty == 'Easy') {
        questions = [
          'What is the difference between a process and a thread?',
          'What is the purpose of version control systems like Git?',
          'What is an algorithm?',
          'What is the difference between stack and heap memory?',
          'What is Object-Oriented Programming (OOP)?',
        ];
      } else if (widget.difficulty == 'Medium') {
        questions = [
          'Explain the difference between SQL and NoSQL databases.',
          'What is RESTful API and how does it work?',
          'What are the SOLID principles in software development?',
          'Explain the concept of Big O notation.',
          'What is the difference between authentication and authorization?',
        ];
      } else {
        // Hard
        questions = [
          'Explain microservices architecture and its advantages over monolithic architecture.',
          'What is the CAP theorem in distributed systems?',
          'How would you design a scalable URL shortener service?',
          'Explain different caching strategies and when to use them.',
          'What is the difference between optimistic and pessimistic locking?',
        ];
      }
    } else {
      // Flutter Developer
      if (widget.difficulty == 'Easy') {
        questions = [
          'What is Flutter?',
          'What is a widget in Flutter?',
          'What is the difference between StatelessWidget and StatefulWidget?',
          'What is Hot Reload in Flutter?',
          'What is the purpose of pubspec.yaml file?',
        ];
      } else if (widget.difficulty == 'Medium') {
        questions = [
          'Explain the Flutter widget tree and element tree.',
          'What is the difference between mainAxisAlignment and crossAxisAlignment?',
          'How does setState() work in Flutter?',
          'What are keys in Flutter and why are they important?',
          'Explain the lifecycle methods of a StatefulWidget.',
        ];
      } else {
        // Hard
        questions = [
          'Explain the difference between InheritedWidget and Provider.',
          'How does Flutter render widgets and what is the render pipeline?',
          'What is the difference between async, async* and sync* in Dart?',
          'Explain Isolates in Dart and when would you use them.',
          'How would you optimize the performance of a Flutter app with large lists?',
        ];
      }
    }
    
    return questions[_currentQuestion];
  }

  int getTotalQuestions() {
    if (widget.difficulty == 'Easy') {
      return 5;
    } else if (widget.difficulty == 'Medium') {
      return 5;
    } else {
      // Hard
      return 5;
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),// Header padding
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),//arrow back icon
                    color: const Color(0xFF0A0F2E),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  Expanded( //title in center
                    child: Text(
                      '${widget.position} - ${widget.difficulty}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0A0F2E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for back button
                ],
              ),
            ),

            Expanded(//box with question and answer field
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // Progress and Timer Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Question Number Pill
                          Container(//question box padding
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB3E5FC),//light blue color of question box
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Question ${_currentQuestion + 1}/${getTotalQuestions()}',
                              style: const TextStyle(
                                color: Color(0xFF0A0F2E),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          // Timer and Pause Icon
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  _isPaused ? Icons.play_arrow : Icons.pause,
                                  color: const Color.fromARGB(255, 118, 164, 207),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPaused = !_isPaused;
                                  });
                                },
                              ),
                              Text(
                                _timer,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0A0F2E),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Question Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 24,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey[300]!,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          getCurrentQuestion(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0A0F2E),
                            height: 1.5,// line height of question text
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Answer Input Field
                      TextField(
                        controller: _answerController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Type your answer',
                          hintStyle: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 16,
                          ),
                          filled: true,
                          fillColor: const Color.fromARGB(255, 255, 255, 255),//input field background color
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey[300]!,//
                              width: 1,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder( //border when input field is press
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFB3E5FC),
                              width: 2, //border width when input field is focused
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric( //padding inside input field
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Voice Input Button
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 24, 24, 24),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.mic,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Voice recording started...'),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Navigation Buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Back Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (_currentQuestion > 0) {
                          setState(() {
                            _currentQuestion--;
                          });
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      style: OutlinedButton.styleFrom(//style for back button
                        side: const BorderSide(
                          color: Color.fromARGB(255, 2, 2, 2),
                          width: 2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Back',
                        style: TextStyle(
                          color: Color(0xFF0A0F2E),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Next Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to ResultScreen after last question
                        if (_currentQuestion >= getTotalQuestions() - 1) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ResultScreen(),
                            ),
                          );
                        } else {
                          setState(() {
                            _currentQuestion++;
                            _answerController.clear();
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB3E5FC),//light blue color for next button
                        foregroundColor: const Color(0xFF0A0F2E),//color of text
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          color: Color(0xFF0A0F2E),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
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
