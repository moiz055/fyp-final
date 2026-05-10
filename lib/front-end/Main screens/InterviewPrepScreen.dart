import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../controllers/interview_controller.dart';
import '../../../screens/interview_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/app_card.dart';
import '../../widgets/primary_gradient_button.dart';
import '../../widgets/section_header.dart';

class InterviewPrepScreen extends StatefulWidget {
  const InterviewPrepScreen({super.key});

  @override
  State<InterviewPrepScreen> createState() => _InterviewPrepScreenState();
}

class _InterviewPrepScreenState extends State<InterviewPrepScreen> {
  final InterviewController _controller = InterviewController();
  
  String? _selectedPosition;
  String? _selectedDifficulty;
  bool _isLoading = false;
  
  final List<String> _positions = [
    'Software Engineer',
    'Flutter Developer',
    'Backend Engineer',
    'Frontend Engineer',
    'Full Stack Developer',
    'Mobile App Developer',
    'DevOps Engineer',
    'Data Analyst',
    'Data Engineer',
    'Machine Learning Engineer',
    'AI Engineer',
    'QA Engineer',
    'Cybersecurity Analyst',
    'Product Manager',
    'UI UX Designer',
  ];

  bool get _canStart => _selectedPosition != null && _selectedDifficulty != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startInterview() async {
    if (!_canStart) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both position and difficulty'), backgroundColor: AppColors.warning),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      _controller.setPreferences(_selectedPosition!, _selectedDifficulty!);
      final success = await _controller.startInterview(AuthService.instance.currentUser!.uid);
      
      if (!success) {
        throw Exception(_controller.error ?? 'Failed to start interview');
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => InterviewScreen(controller: _controller)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting interview: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showCameraPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.camera_alt, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Text('Camera Access', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
          content: const Text(
            'This app needs access to your camera and microphone to conduct the AI interview. Please allow access to continue.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Camera access is required'), backgroundColor: AppColors.error),
                );
              },
              child: const Text('Deny', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _startInterview();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Allow'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Start Interview',
              subtitle: 'Configure your AI interview session',
            ),
            const SizedBox(height: 32),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Name of the Position', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedPosition,
                        isExpanded: true,
                        hint: const Text('Select a role'),
                        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primaryBlue),
                        items: _positions.map((String position) {
                          return DropdownMenuItem<String>(
                            value: position,
                            child: Text(position, style: const TextStyle(color: AppColors.textPrimary)),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() => _selectedPosition = newValue);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Difficulty Level', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildDifficultyButton('Easy'),
                      const SizedBox(width: 12),
                      _buildDifficultyButton('Medium'),
                      const SizedBox(width: 12),
                      _buildDifficultyButton('Hard'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (!_canStart)
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Please select both position and difficulty level',
                    style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            PrimaryGradientButton(
              text: 'Start Interview',
              isLoading: _isLoading,
              onPressed: _canStart ? _showCameraPermissionDialog : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(String label) {
    final isSelected = _selectedDifficulty == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedDifficulty = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : Colors.white,
            border: Border.all(color: isSelected ? AppColors.primaryBlue : Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}