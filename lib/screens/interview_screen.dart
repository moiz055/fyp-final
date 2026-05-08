import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../controllers/interview_controller.dart';
import '../services/emotion_detection_service.dart';
import '../services/emotion_firestore_service.dart';
import '../services/nlp_evaluation_service.dart';
import 'result_screen.dart'; // Import the new ResultScreen

class InterviewScreen extends StatefulWidget {
  final InterviewController controller;

  const InterviewScreen({super.key, required this.controller});

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  final TextEditingController _answerController = TextEditingController();
  bool _isSubmitting = false;

  CameraController? _cameraController;
  Timer? _frameTimer;
  bool _isProcessingFrame = false;
  int _frameIndex = 0;

  final EmotionDetectionService _emotionService = EmotionDetectionService();
  final EmotionFirestoreService _emotionFirestore = EmotionFirestoreService();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      // Prefer front camera
      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (!mounted) return;
      setState(() {});

      // Start taking frames every 3 seconds
      _frameTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        _captureAndProcessFrame();
      });
    } catch (e) {
      print("Camera initialization failed: $e");
    }
  }

  Future<void> _captureAndProcessFrame() async {
    if (!mounted || _cameraController == null || !_cameraController!.value.isInitialized) return;
    if (_isProcessingFrame) return; // Prevent multiple simultaneous uploads
    if (widget.controller.currentSessionId == null) return; // Session not started yet

    _isProcessingFrame = true;
    _frameIndex++;
    
    try {
      final XFile imageFile = await _cameraController!.takePicture();
      // Note: XFile from camera plugin is usually saved as JPEG anyway.

      // Send to FastAPI
      final prediction = await _emotionService.processFrame(
        frameFile: File(imageFile.path),
        sessionId: widget.controller.currentSessionId!,
        frameIndex: _frameIndex,
      );

      // Save to Firestore
      await _emotionFirestore.saveFramePrediction(
        widget.controller.currentSessionId!,
        'frame_$_frameIndex',
        prediction,
        questionIndex: widget.controller.currentIndex,
        interviewPosition: widget.controller.selectedPosition,
      );
    } catch (e) {
      print('Error capturing/sending frame: $e');
    } finally {
      if (mounted) {
        _isProcessingFrame = false;
      }
    }
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    _cameraController?.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _submitAnswer() async {
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an answer'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Check if this is the last question BEFORE submitting
      final isLastQuestion = widget.controller.currentIndex >= widget.controller.selectedQuestions.length - 1;
      
      // Submit the answer
      final result = await widget.controller.submitAnswer(_answerController.text.trim());

      if (!mounted) return;

      // Check if submission succeeded
      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save answer. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // Show warning if AI feedback was unavailable (but answer was saved)
      if (result.warningMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(result.warningMessage!)),
              ],
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // If this was the last question, complete interview and navigate to results
      if (isLastQuestion) {
        // Aggregate emotion summary before completing the session
        final sessId = widget.controller.currentSessionId;
        if (sessId != null) {
          await _emotionFirestore.aggregateAndSaveSummary(sessId);
        }

        await widget.controller.completeInterview();
        
        // Call NLP function to batch process answers asynchronously
        if (sessId != null) {
          NlpEvaluationService.evaluateInterview(sessId); // fire and forget
        }
        
        if (mounted) {
          // Calculate result stats
          final total = widget.controller.selectedQuestions.length;
          final evaluations = widget.controller.evaluations.values.toList();
          
          int correct = 0;
          int wrong = 0;
          int skipped = 0;
          double totalScore = 0.0;
          int validScoresCount = 0;

          // Process evaluations
          for (var eval in evaluations) {
            if (eval.score == null) {
              skipped++;
            } else {
              totalScore += eval.score!;
              validScoresCount++;
              if (eval.score! >= 7) {
                correct++;
              } else {
                wrong++;
              }
            }
          }
          
          // Add remaining questions as skipped if evaluations count < total
          // (Though technically logic ensures evaluations match questions answered)
          skipped += (total - evaluations.length);

          // Calculate average metrics
          double avgScore = validScoresCount > 0 ? (totalScore / validScoresCount) / 10.0 : 0.0;
          
          final confidence = (avgScore + 0.1).clamp(0.0, 1.0);
          final accuracy = avgScore;
          final relevance = (avgScore + 0.05).clamp(0.0, 1.0);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ResultScreen(
                correct: correct,
                skipped: skipped,
                wrong: wrong,
                total: total,
                accuracy: accuracy,
                relevance: relevance,
                sessionId: widget.controller.currentSessionId,
                onRestart: () {
                  // Pop all the way back to start a new interview
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                onBackHome: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ),
          );
        }
      } else {
        // Move to next question
        widget.controller.nextQuestion();
        _answerController.clear();
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting answer: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.controller.currentQuestion;
    
    // If no current question, show loading
    if (currentQuestion == null) {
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
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }
    
    final progress = widget.controller.currentIndex + 1;
    final total = widget.controller.selectedQuestions.length;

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
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header with progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Progress indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB3E5FC).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Question $progress of $total',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A0F2E),
                        ),
                      ),
                    ),
                    // Exit button
                    IconButton(
                      icon: const Icon(Icons.close),
                      color: const Color(0xFF0A0F2E),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Exit Interview?'),
                            content: const Text(
                              'Are you sure you want to exit? Your progress will be lost.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context); // Close dialog
                                  Navigator.pop(context); // Exit interview
                                },
                                child: const Text(
                                  'Exit',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Progress bar
                LinearProgressIndicator(
                  value: progress / total,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFB3E5FC)),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 32),

                // Question card
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A0F2E).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            currentQuestion.category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0A0F2E),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Question text
                        Text(
                          currentQuestion.question,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A0F2E),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Answer input field
                        const Text(
                          'Your Answer',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0A0F2E),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _answerController,
                            maxLines: 8,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF0A0F2E),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Type your answer here...',
                              hintStyle: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.all(16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitAnswer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB3E5FC),
                      foregroundColor: const Color(0xFF0A0F2E),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0A0F2E)),
                            ),
                          )
                        : Text(
                            progress == total ? 'Finish Interview' : 'Submit Answer',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ), // End Padding
          if (_cameraController != null && _cameraController!.value.isInitialized)
            Positioned(
              top: 60,
              right: 24,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 110,
                    height: 150,
                    child: CameraPreview(_cameraController!),
                  ),
                ),
              ),
            ),
        ], // End Stack children
      ),
    ),
  ),
);
  }
}
