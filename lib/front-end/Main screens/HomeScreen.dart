import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  String _getUserName() {
    final user = AuthService.instance.currentUser;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    if (user?.email != null) {
      // Extract name from email (before @)
      return user!.email!.split('@')[0];
    }
    return 'User';
  }

  Future<void> _handleSignOut() async {
    try {
      await AuthService.instance.signOut();
      // Navigate back to login screen
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = _getUserName();
    return Scaffold(
      body: Container( // Background gradient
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),// Main content padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, //
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column( 
                        crossAxisAlignment: CrossAxisAlignment.start, //Align everything to the left side
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.waving_hand,
                                color: Color(0xFFFFB800),
                                size: 24,
                              ),
                              const SizedBox(width: 8), // Spacing between icon and text
                              Expanded( 
                                child: Text(
                                  'Welcome, $userName',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0A0F2E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: const [
                              Icon( // Lightbulb icon
                                Icons.lightbulb_outline, 
                                color: Color(0xFF5A607D),
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Confidence comes from preparation',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF5A607D),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Sign out button
                    IconButton(
                      onPressed: _handleSignOut,
                      icon: const Icon(Icons.logout),
                      tooltip: 'Sign Out',
                      color: const Color(0xFF141A69),
                    ),
                    const SizedBox(width: 8),
                    Container( 
                      decoration: BoxDecoration( // Profile icon background
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF141A69), Color(0xFF2A3BAF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF141A69).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.transparent,
                        child: Icon(Icons.person, color: Colors.white),// Profile icon color iner
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24), // Spacing between profile section and image banner

                // Image banner with overlay
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16), // Rounded corners
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromARGB(255, 46, 21, 10).withOpacity(0.2), // Shadow color of image container
                        blurRadius: 15,
                        spreadRadius: 2,// Shadow spread
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),// image to corners
                    child: Stack(
                      children: [
                        Image.asset(
                          'assets/images/computer.jpg',
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          height: 170,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.3),
                              ],
                            ),
                          ),
                        ),
                        Positioned( //test start spositioned text over image
                          bottom: 16,
                          left: 16,
                          child: Row(
                            children: const [
                              Icon(Icons.star, color: Colors.amber, size: 20),
                              SizedBox(width: 4),
                              Text(
                                'Start your journey today!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row( // Quick Action header
                  children: const [
                    Icon(
                      Icons.rocket_launch,
                      color: Color(0xFF141A69),
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Quick Action',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A0F2E),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Container( // Start Interview button container
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color.fromARGB(255, 20, 105, 101), Color(0xFF2A3BAF)], // Button gradient colors
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF141A69).withOpacity(0.3),// Shadow color of start interview button
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/interview-prep');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB3E5FC),
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),// Button padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.play_circle_fill, color: Color(0xFF0A0F2E), size: 24),
                        SizedBox(width: 12),
                        Text(
                          'Start Interview',
                          style: TextStyle(
                            color: Color(0xFF0A0F2E),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, color: Color.fromARGB(179, 15, 15, 15), size: 20),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    if (index == 0) {
                      setState(() {
                        _currentIndex = 0;
                      });
                    } else if (index == 1) {
                      Navigator.pushNamed(context, '/recentInterview').then((_) {
                        setState(() {
                          _currentIndex = 0;
                        });
                      });
                    } else if (index == 2) {
                      Navigator.pushNamed(context, '/resources').then((_) {
                        setState(() {
                          _currentIndex = 0;
                        });
                      });
                    } else if (index == 3) {
                      Navigator.pushNamed(context, '/profile').then((_) {
                        setState(() {
                          _currentIndex = 0;
                        });
                      });
                    }
                  },
                  selectedItemColor: const Color(0xFF141A69), // Selected item color
                  unselectedItemColor: const Color.fromARGB(255, 179, 181, 189),
                  backgroundColor: Colors.white.withOpacity(0.95),
                  elevation: 8,
                  type: BottomNavigationBarType.fixed,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.history),
                      label: 'Recent',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.library_books),
                      label: 'Resources',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person),
                      label: 'Profile',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}