import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';

class QuickReplyChips extends StatelessWidget {
  final List<String> replies;
  final void Function(String) onTap;

  const QuickReplyChips({super.key, required this.replies, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 52, right: 16, bottom: 8, top: 2),
      child: Wrap(
        spacing: 8, runSpacing: 8,
        children: replies.asMap().entries.map((e) {
          return InkWell(
            onTap:        () => onTap(e.value),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color:        AppColors.primaryBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border:       Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
              ),
              child: Text(
                e.value,
                style: const TextStyle(
                  fontFamily: 'Poppins', fontSize: 12.5,
                  fontWeight: FontWeight.w600, color: AppColors.primaryBlue,
                ),
              ),
            ),
          ).animate().fadeIn(delay: (e.key * 80).ms).scale(
                begin: const Offset(0.9, 0.9), end: const Offset(1, 1),
              );
        }).toList(),
      ),
    );
  }
}