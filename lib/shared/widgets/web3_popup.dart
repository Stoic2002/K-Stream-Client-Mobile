import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

class Web3Popup extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;

  const Web3Popup({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface, // Solid fallback or semi-transparent
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        // Glass effect requires BackdropFilter but passing context outside might be cleaner.
        // For simplicity and performance, we stick to AppColors.surface (which is likely dark)
        // or a manual semi-transparent color.
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            child,
            if (actions != null) ...[
              const SizedBox(height: 24),
              Row(
                children: actions!
                    .map((action) => Expanded(child: action))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
