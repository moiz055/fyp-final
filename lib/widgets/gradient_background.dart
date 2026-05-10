import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final bool useLightGradient;

  const GradientBackground({
    super.key,
    required this.child,
    this.useLightGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: useLightGradient ? AppColors.lightGradient : AppColors.mainGradient,
      ),
      child: SafeArea(
        child: child,
      ),
    );
  }
}
