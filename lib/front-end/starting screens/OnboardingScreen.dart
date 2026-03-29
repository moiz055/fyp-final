import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Controls horizontal swiping between onboarding pages
  final PageController _pageController = PageController();
  // Tracks which page the user is currently on
  int _currentIndex = 0;

  // Static data for each onboarding page (image + title + description)
  final List<_OnboardingPageData> _pages = const <_OnboardingPageData>[
    _OnboardingPageData(
      imagePath: 'assets/images/Onboarding2.png',
      title: 'Simulate Real\nInterviews',
      description:
          'Answer AI questions and feel real interview\npressure—minus the stress.',
    ),
    _OnboardingPageData(
      imagePath: 'assets/images/Onboarding3.png',
      title: 'Personalized\nImprovement Plans',
      description:
          'Get tips, practice, and resources to boost skills\nand land your dream job.',
    ),
  ];

  void _goToHome() async {
    // Mark onboarding as completed so we don't show it again on next app start
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('seenOnboarding', true);
    } catch (e) {
      // If saving fails, continue anyway (no crash or block)
    }
    if (!mounted) return;
    // Replace current screen so user can't go back to onboarding
    Navigator.of(context).pushReplacementNamed('/welcome');
  }

  void _nextPage() {
    if (_currentIndex < _pages.length - 1) {
      // Animate to next onboarding page
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      // Last page reached: go to welcome screen
      _goToHome();
    }
  }

  void _prevPage() {
    if (_currentIndex > 0) {
      // Animate to previous page if not on the first one
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  // Constrain content so it doesn't get too wide on large screens (web/tablet)
  final double maxContentWidth = 420;
  // Simple light background color (white theme)
  final Color backgroundColor = const Color.fromARGB(255, 255, 255, 255);//general background color
  // Color for the Skip button text
  final Color skipColor = const Color(0xFF0A0F2E); // Dark blue for skip button

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),//padding around skip button
                  child: Row(
                    children: <Widget>[
                      const Spacer(),
                      // Skip button: jump directly to Welcome screen
                      TextButton(
                        onPressed: _goToHome,
                        child: Text('Skip', style: TextStyle(color: skipColor)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    // Update current index when user swipes between pages
                    onPageChanged: (int index) => setState(() => _currentIndex = index),
                    itemBuilder: (BuildContext context, int index) {
                      final _OnboardingPageData data = _pages[index];
                      return _OnboardingCard(
                        data: data,
                        pageIndex: index,
                        currentIndex: _currentIndex,
                        totalCount: _pages.length,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                _BottomNavBar(
                  onBack: _prevPage,
                  onNext: _nextPage,
                  isFirst: _currentIndex == 0,
                  isLast: _currentIndex == _pages.length - 1,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({
    required this.data,
    required this.pageIndex,
    required this.currentIndex,
    required this.totalCount,
  });

  final _OnboardingPageData data;
  final int pageIndex;
  final int currentIndex;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    // Title and description color styles
    final Color titleColor = const Color(0xFF0A0F2E); // Dark blue for title
    final Color descColor = const Color(0xFF5A607D); // Gray for description

    final double screenH = MediaQuery.of(context).size.height;
    double imageHeight = screenH * 0.42;
    if (imageHeight < 260) imageHeight = 260;
    if (imageHeight > 420) imageHeight = 420;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Main illustration for this onboarding step
          Image.asset(
            data.imagePath,
            height: imageHeight,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 20),//adjest the gap between image and text
          // Page title text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              data.title,
              textAlign: TextAlign.center,
              style: TextStyle(// Title text style
                color: titleColor,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),// Adjusted line height for better readability
            ),
          ),
          const SizedBox(height: 8),// Gap between title and description
          // Page description/explanation text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              data.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: descColor,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({
    required this.onBack,
    required this.onNext,
    required this.isFirst,
    required this.isLast,
  });

  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    // Colors for bottom navigation container and buttons
    final Color containerBg = const Color(0xFFE8EEF7); // Light background of nav bar
    final Color innerBtn = const Color.fromARGB(255, 153, 221, 241); // background (theme color)
    final Color enabledIcon = const Color.fromARGB(255, 46, 24, 10); // Icon color when enabled
    final Color disabledIcon = const Color.fromARGB(255, 46, 23, 10); // Icon color when disabled
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: containerBg.withOpacity(0.9),//
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _RoundIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: isFirst ? null : onBack,
            color: isFirst ? disabledIcon.withOpacity(0.4) : enabledIcon,
            background: innerBtn.withOpacity(isFirst ? 0.5 : 1),
          ),
          const SizedBox(width: 16),
          _RoundIconButton(
            icon: isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
            onTap: onNext,
            color: enabledIcon,
            background: innerBtn,
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(0),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
        ),
        // Icon displayed inside circular-ish button
        child: Icon(icon, color: color),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.imagePath,
    required this.title,
    required this.description,
  });

  final String imagePath;
  final String title;
  final String description;
}