import 'package:flutter/material.dart';
import '../services/interview_result_service.dart';
import '../models/interview_final_result.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';

class ResultScreen extends StatefulWidget {
  final int correct;
  final int skipped;
  final int wrong;
  final int total;
  final double accuracy;
  final double relevance;
  final String? sessionId;
  final VoidCallback onRestart;
  final VoidCallback onBackHome;

  const ResultScreen({
    super.key,
    required this.correct,
    required this.skipped,
    required this.wrong,
    required this.total,
    required this.accuracy,
    required this.relevance,
    this.sessionId,
    required this.onRestart,
    required this.onBackHome,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool isLoading = true;
  InterviewFinalResult? finalResult;
  final InterviewResultService _resultService = InterviewResultService();

  @override
  void initState() {
    super.initState();
    print("ResultScreen opened.");
    _loadAndComputeResult();
  }

  Future<void> _loadAndComputeResult() async {
    if (widget.sessionId == null) {
      if (mounted) setState(() => isLoading = false);
      return;
    }
    try {
      print("Fetching and computing session result for: ${widget.sessionId}");
      final result = await _resultService.generateAndSaveFinalResult(widget.sessionId!);
      if (mounted) {
        setState(() {
          finalResult = result;
          isLoading = false;
        });
      }
      print("Result computed and saved for session: ${widget.sessionId}");
    } catch (e) {
      print("Error loading result: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget _buildProgressBar(String label, String numberText, double progressValue, Color barColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(numberText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progressValue.clamp(0.0, 1.0),
            minHeight: 10,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: widget.onBackHome,
        ),
        title: const Text('Interview Result', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        child: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Calculating final results...'),
                ],
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Fallback to widget data if network fails
                    _buildFinalPerformance(),
                    const SizedBox(height: 24),
                    _buildScoreOverview(),
                    const SizedBox(height: 24),
                    _buildQuestionSummary(),
                    const SizedBox(height: 24),
                    _buildEmotionAnalysis(),
                    const SizedBox(height: 48),

                    // Buttons
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: widget.onBackHome,
                        child: const Text('Back to Home', style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: Colors.blueAccent),
                        ),
                        onPressed: widget.onRestart,
                        child: const Text('Restart Interview', style: TextStyle(fontSize: 16, color: Colors.blueAccent)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildFinalPerformance() {
    final lbl = finalResult?.performanceLabel ?? 'Evaluating...';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text('Overall Performance', style: TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(lbl, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
        ],
      ),
    );
  }

  Widget _buildScoreOverview() {
    double? accuracy = finalResult?.overallAccuracy;
    double? relevance = finalResult?.overallRelevance;
    double? confidence = finalResult?.confidenceLevel?.toDouble();
    int? overallScore = finalResult?.overallScore;
    
    String accText = accuracy == null ? 'Pending' : '${accuracy.round()}%';
    String relText = relevance == null ? 'Pending' : '${relevance.round()}%';
    String confText = confidence == null ? 'Not available' : '${confidence.round()}%';
    String overallText = overallScore == null ? 'Pending' : '$overallScore%';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Score Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _buildProgressBar('Overall Score', overallText, (overallScore ?? 0) / 100.0, Colors.blue),
          _buildProgressBar('Accuracy Score', accText, (accuracy ?? 0) / 100.0, Colors.green),
          _buildProgressBar('Relevance Score', relText, (relevance ?? 0) / 100.0, Colors.orange),
          _buildProgressBar('Confidence Level', confText, (confidence ?? 0) / 100.0, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildQuestionSummary() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Question Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildSummaryRow('Total Questions', '${finalResult?.totalQuestions ?? widget.total}'),
          _buildSummaryRow('Attempted Questions', '${finalResult?.attemptedQuestions ?? (widget.total - widget.skipped)}'),
          _buildSummaryRow('Correct Answers', '${finalResult?.correctAnswers ?? widget.correct}'),
          _buildSummaryRow('Wrong Answers', '${finalResult?.wrongAnswers ?? widget.wrong}'),
          _buildSummaryRow('Skipped Questions', '${finalResult?.skippedQuestions ?? widget.skipped}'),
        ],
      ),
    );
  }

  Widget _buildEmotionAnalysis() {
    String domEmotion = finalResult?.dominantEmotion ?? 'Not available';
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Emotion Analysis', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildSummaryRow('Dominant Emotion', domEmotion),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.black87)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }
}
