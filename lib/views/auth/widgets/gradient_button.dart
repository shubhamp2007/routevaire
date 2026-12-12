import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:routevaire/config/app_colors.dart';

class GradientButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;

  const GradientButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: double.infinity,
        height: 44,
        decoration: (isEnabled && !isLoading)
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF582798), Color(0xFF381466)],
                  stops: [0.3597, 0.7884],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  transform: GradientRotation(21.3 * math.pi / 180),
                ),
              )
            : BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppColors.disabledGray,
              ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: (isLoading || !isEnabled) ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 30),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
