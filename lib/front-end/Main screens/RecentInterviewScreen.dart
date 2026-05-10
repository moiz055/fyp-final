import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/app_card.dart';
import '../../widgets/state_views.dart';
import '../../../screens/result_screen.dart';

class RecentInterviewScreen extends StatelessWidget {
  const RecentInterviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = AuthService.instance.currentUser?.uid;

    return GradientBackground(
      child: Column(
        children: [
          // Header Section
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Icon(Icons.history, color: AppColors.primaryBlue, size: 32),
                const SizedBox(width: 16),
                const Text(
                  'Recent Interviews',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: userId == null
                ? const EmptyStateView(message: 'Please login to view recent interviews', icon: Icons.person_off)
                : StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('interview_sessions')
                        .where('userId', isEqualTo: userId)
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return ErrorStateView(
                          error: 'Error loading interviews: ${snapshot.error}',
                          onRetry: () {},
                        );
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const LoadingView(message: 'Loading interviews...');
                      }

                      final docs = snapshot.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return const EmptyStateView(
                          message: 'No recent interviews found.\nStart your first interview today!',
                          icon: Icons.inbox_outlined,
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;
                          final sessionId = docs[index].id;
                          return _buildInterviewCard(context, data, sessionId);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterviewCard(BuildContext context, Map<String, dynamic> data, String sessionId) {
    final position = data['position'] as String? ?? 'Unknown Position';
    final difficulty = data['difficulty'] as String? ?? 'Unknown';
    final status = data['status'] as String? ?? 'unknown';
    final score = (data['overallScore'] as num?)?.toInt();
    final attempted = data['attemptedQuestions'] as int?;
    final total = data['totalQuestions'] as int?;
    
    // Format Date without intl
    String dateStr = 'Unknown date';
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      dateStr = '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    }

    // Determine colors
    Color difficultyColor = AppColors.primaryBlue;
    if (difficulty.toLowerCase() == 'easy') difficultyColor = AppColors.success;
    if (difficulty.toLowerCase() == 'medium') difficultyColor = AppColors.warning;
    if (difficulty.toLowerCase() == 'hard') difficultyColor = AppColors.error;

    Color scoreColor = Colors.grey;
    if (score != null) {
      if (score >= 80) scoreColor = AppColors.success;
      else if (score >= 60) scoreColor = AppColors.warning;
      else scoreColor = AppColors.error;
    }

    return AppCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ResultScreen(
            sessionId: sessionId,
            correct: 0,
            skipped: 0,
            wrong: 0,
            total: total ?? 0,
            accuracy: 0,
            relevance: 0,
            onRestart: () => Navigator.of(context).pop(),
            onBackHome: () => Navigator.of(context).pop(),
          )),
        );
      },
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  position,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: difficultyColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: difficultyColor.withOpacity(0.5)),
                ),
                child: Text(
                  difficulty,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: difficultyColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(dateStr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: status == 'completed' ? AppColors.success.withOpacity(0.1) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: status == 'completed' ? AppColors.success : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (status == 'completed') ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStat('Score', '${score ?? '-'}%', scoreColor),
                _buildStat('Questions', '${attempted ?? '-'}/${total ?? '-'}', AppColors.textPrimary),
                _buildStat('Result', data['performanceLabel'] ?? 'Pending', AppColors.textPrimary),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor),
        ),
      ],
    );
  }
}
