import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../controllers/interview_controller.dart';
import '../../../screens/interview_screen.dart';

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
  
  // Expanded positions list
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
        const SnackBar(
          content: Text('Please select both position and difficulty'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Set preferences first
      _controller.setPreferences(_selectedPosition!, _selectedDifficulty!);
      
      // Start interview with user ID
      final success = await _controller.startInterview(
        AuthService.instance.currentUser!.uid,
      );
      
      if (!success) {
        throw Exception(_controller.error ?? 'Failed to start interview');
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InterviewScreen(controller: _controller),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting interview: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
// Shows a popup dialog asking user for camera permission
  void _showCameraPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // User must click a button to close
      builder: (BuildContext context) {
        return AlertDialog(
          // Rounded corners for the dialog box
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), // Change this number for more/less rounding
          ),
          // Title section with camera icon and text
          title: Row(
            children: [
              // Icon container with light blue background
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFB3E5FC).withOpacity(0.3), // Light blue with transparency
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.camera_alt, // Camera icon
                  color: Color(0xFF0A0F2E), // Dark blue color
                  size: 24, // Icon size
                ),
              ),
              const SizedBox(width: 12),
              // Dialog title text
              const Expanded(
                child: Text(
                  'Camera Access', // Change this to modify dialog title
                  style: TextStyle(
                    color: Color(0xFF0A0F2E),
                    fontWeight: FontWeight.bold,
                    fontSize: 20, // Title size
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'This app needs access to your camera to conduct the AI interview. Please allow camera access to continue.', 
            style: TextStyle(
              color: Color(0xFF5A607D), // Gray color for body text
              fontSize: 15,
              height: 1.4, // Line height for readability
            ),
          ),
          // Dialog buttons (Deny and Allow)
          actions: [
            // "Deny" button - closes dialog and shows error message
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
                // Show red error message at bottom of screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Camera access is required to start the interview'), // Error message text
                    backgroundColor: Colors.red, 
                    duration: Duration(seconds: 2), //error message duration
                  ),
                );
              },
              child: const Text(
                'Deny', // Button text
                style: TextStyle(
                  color: Color(0xFF5A607D),
                  fontSize: 16,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
                _startInterview(); // Start the interview
              },
              // Button styling
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB3E5FC), // Light blue background
                foregroundColor: const Color(0xFF0A0F2E), // Dark text color
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8), // Rounded corners
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // Button padding
              ),
              child: const Text(
                'Allow', // Button text
                style: TextStyle(
                  color: Color(0xFF0A0F2E),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        //main Background gradient (3 colors blending from top-left to bottom-right)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,   // Start point of gradient
            end: Alignment.bottomRight,  // End point of gradient
            colors: [
              Color(0xFFF5F7FA), // Light gray-blue
              Color(0xFFE8EEF7), // Slightly darker blue
              Color(0xFFF0F4FF), // Lightest blue
            ],
          ),
        ),
        child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), // Screen padding
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // HEADER SECTION 
                // Back button, title, and spacing
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      color: const Color.fromRGBO(5, 5, 100, 1), // Dark blue color of icon arrow
                      onPressed: () {
                        Navigator.pop(context); // Go back to previous screen
                      },
                    ),
                    // Screen title - centered
                    const Expanded(
                      child: Text(
                        'Start Interview', 
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24, // Title size
                          fontWeight: FontWeight.bold,
                          color: Color.fromRGBO(5, 5, 100, 1), // Dark blue
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Empty space to balance back button
                  ],
                ),
                const SizedBox(height: 24), // Space after header

                // POSITION DROPDOWN SECTION 
                // Label for position dropdown
                Align(
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Name of the Position',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0A0F2E),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE0E0E0),
                      width: 1,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedPosition, // Currently selected position
                      isExpanded: true, // Takes full width
                      icon: const Icon(Icons.keyboard_arrow_down, color: Color.fromRGBO(5, 5, 100, 1)), // Dropdown arrow
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color.fromRGBO(14, 14, 15, 1), // Text color
                      ),
                      // Create dropdown items from positions list
                      items: _positions.map((String position) {
                        final bool isComingSoon = position == 'Data Science'; // Mark Data Science as coming soon 
                        return DropdownMenuItem<String>(
                          value: position,
                          enabled: !isComingSoon, // Disable if coming soon
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Position name text
                              Text(
                                position,
                                style: TextStyle(
                                  color: isComingSoon ? Colors.grey : const Color.fromRGBO(14, 14, 15, 1), // Gray if disabled
                                ),
                              ),
                              // "Coming Soon" badge (only shows for disabled items)
                              if (isComingSoon)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.2), // Light orange background
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Coming Soon', // Badge text
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.orange, // Orange text
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                      // When user selects a new position
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedPosition = newValue; // Update selected position
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16), // Space after dropdown

                //  DIFFICULTY LEVEL SECTION 
                // Label for difficulty buttons
                Align(
                  alignment: Alignment.centerLeft, // Align text to left
                  child: const Text(
                    'Difficulty Level', // Label text - change as needed
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color.fromRGBO(5, 5, 100, 1), // Dark blue
                    ),
                  ),
                ),
                const SizedBox(height: 12), // Space between label and buttons
                // Three difficulty buttons in a row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Easy difficulty button
                    Expanded(
                      child: DifficultyButton(
                        label: 'Easy', // Button text
                        isSelected: _selectedDifficulty == 'Easy', // Check if this is selected
                        onTap: () {
                          setState(() {
                            _selectedDifficulty = 'Easy'; // Update selection
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12), // Space between buttons
                    // Medium difficulty button
                    Expanded(
                      child: DifficultyButton(
                        label: 'Medium', // Button text
                        isSelected: _selectedDifficulty == 'Medium', // Check if this is selected
                        onTap: () {
                          setState(() {
                            _selectedDifficulty = 'Medium'; // Update selection
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12), // Space between buttons
                    // Hard difficulty button
                    Expanded(
                      child: DifficultyButton(
                        label: 'Hard', // Button text
                        isSelected: _selectedDifficulty == 'Hard', // Check if this is selected
                        onTap: () {
                          setState(() {
                            _selectedDifficulty = 'Hard'; // Update selection
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24), // Space after difficulty buttons

                // Validation message
                if (!_canStart)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Please select both position and difficulty level',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                //  START INTERVIEW BUTTON 
                SizedBox(
                  width: double.infinity, // Full width button
                  child: ElevatedButton(
                    onPressed: _isLoading || !_canStart ? null : _showCameraPermissionDialog,
                    // Button styling
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB3E5FC), // Light blue background
                      foregroundColor: const Color(0xFF0A0F2E), // Dark text
                      padding: const EdgeInsets.symmetric(vertical: 16), // Vertical padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12), // Rounded corners
                      ),
                      elevation: 0, // No shadow
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0A0F2E)),
                            ),
                          )
                        : const Text(
                            'Start Interview', // Button text - change as needed
                            style: TextStyle(
                              color: Color(0xFF0A0F2E), // Dark blue text
                              fontSize: 16, // Text size
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16), // Space after start button
                // Text button to return to home screen
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/home'); // Navigate to home screen
                  },
                  child: const Text(
                    'Go Back', // Link text - change as needed
                    style: TextStyle(
                      color: Color(0xFF6B7280), // Gray color
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// REUSABLE DIFFICULTY BUTTON WIDGET
class DifficultyButton extends StatelessWidget {
  final String label;       // Text to display on button
  final bool isSelected;    // Whether this button is currently selected
  final VoidCallback onTap; // Function to call when button is tapped

  const DifficultyButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // Call the onTap function when button is tapped
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14), // Vertical padding
        decoration: BoxDecoration(
          // Background color: light blue if selected, white if not
          color: isSelected ? const Color.fromARGB(255, 179, 252, 236) : Colors.white,
          
          borderRadius: BorderRadius.circular(12), // Rounded corners
        ),
        child: Center(
          child: Text(
            label, // Display the button text
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              // Text color: dark blue if selected, darker blue if not
              color: isSelected ? const Color(0xFF0A0F2E) : const Color.fromRGBO(5, 5, 100, 1),
            ),
          ),
        ),
      ),
    );
  }
}