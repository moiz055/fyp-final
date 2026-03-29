import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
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
              // Header with back button
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Color(0xFF141A69),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Learning Resources',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A0F2E),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Boost your skills with curated content',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF5A607D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // YouTube Section
                      Row(
                        children: const [
                          Icon(
                            Icons.play_circle_filled,
                            color: Color(0xFFFF0000),
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'YouTube Channels',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A0F2E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildResourceCard(
                        context,
                        title: 'Technical Interview Prep',
                        description: 'Master coding interviews with expert guidance',
                        platform: 'YouTube',
                        url: 'https://www.youtube.com/results?search_query=technical+interview+preparation',
                        icon: Icons.code,
                        color: const Color(0xFFFF0000),
                      ),


                      _buildResourceCard(
                        context,
                        title: 'System Design Interview',
                        description: 'Design scalable systems like a pro',
                        platform: 'YouTube',
                        url: 'https://www.youtube.com/results?search_query=system+design+interview',
                        icon: Icons.architecture,
                        color: const Color(0xFFFF0000),
                      ),

                      const SizedBox(height: 24),

                      // Udemy Section
                      Row(
                        children: const [
                          Icon(
                            Icons.school,
                            color: Color(0xFFEC5252),
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Udemy Courses',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A0F2E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildResourceCard(
                        context,
                        title: 'Complete Interview Bootcamp',
                        description: 'From basics to advanced interview strategies',
                        platform: 'Udemy',
                        url: 'https://www.udemy.com/courses/search/?q=interview+preparation',
                        icon: Icons.workspace_premium,
                        color: const Color(0xFFEC5252),
                      ),

                      _buildResourceCard(
                        context,
                        title: 'Data Structures & Algorithms',
                        description: 'Master DSA for technical interviews',
                        platform: 'Udemy',
                        url: 'https://www.udemy.com/courses/search/?q=data+structures+algorithms',
                        icon: Icons.data_object,
                        color: const Color(0xFFEC5252),
                      ),

                      _buildResourceCard(
                        context,
                        title: 'Resume Building Masterclass',
                        description: 'Create a resume that gets you hired',
                        platform: 'Udemy',
                        url: 'https://www.udemy.com/courses/search/?q=resume+building',
                        icon: Icons.description,
                        color: const Color(0xFFEC5252),
                      ),
                      const SizedBox(height: 20),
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

  Widget _buildResourceCard(
    BuildContext context, {
    required String title,
    required String description,
    required String platform,
    required String url,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),//space between cards of resources
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),// Shadow position
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _launchURL(url),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(// Icon container color and size
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withOpacity(0.2),// Lighter shade
                        color.withOpacity(0.1),// Even lighter shade
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A0F2E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,// Description text of resource
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5A607D),
                        ),
                      ),
                      const SizedBox(height: 6),//space between description and platform tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB3E5FC).withOpacity(0.3),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          platform,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Color(0xFF5A607D),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
