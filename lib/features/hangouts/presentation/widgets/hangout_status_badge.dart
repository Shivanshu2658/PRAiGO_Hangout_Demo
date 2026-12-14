import 'package:flutter/material.dart';
import 'package:praigo_hangout/core/constants/app_colors.dart';

// card visual states
enum HangoutVisualState { available, almostFull, joined, full }

// small status pill on top right of card
class HangoutStatusBadge extends StatelessWidget {
  const HangoutStatusBadge({
    super.key,
    required this.visualState,
    required this.remainingSpots,
  });

  final HangoutVisualState visualState;
  final int remainingSpots;

  @override
  Widget build(BuildContext context) {
    final spotsLabel = remainingSpots == 1
        ? '1 spot left'
        : '$remainingSpots spots left';

    final (label, icon, bgColor, fgColor, borderColor) = switch (visualState) {
      HangoutVisualState.joined => (
        'Joined',
        Icons.check_circle_rounded,
        AppColors.primaryGreen.withValues(alpha: 0.12),
        AppColors.primaryGreen,
        AppColors.primaryGreen.withValues(alpha: 0.35),
      ),
      HangoutVisualState.full => (
        'Full',
        Icons.group_off_rounded,
        AppColors.fullHangout.withValues(alpha: 0.12),
        AppColors.fullHangout,
        AppColors.fullHangout.withValues(alpha: 0.35),
      ),
      HangoutVisualState.almostFull => (
        spotsLabel,
        Icons.hourglass_bottom_rounded,
        AppColors.almostFull.withValues(alpha: 0.16),
        const Color(0xFF9A6832),
        AppColors.almostFull.withValues(alpha: 0.5),
      ),
      HangoutVisualState.available => (
        spotsLabel,
        Icons.bolt_rounded,
        AppColors.availableSpots.withValues(alpha: 0.10),
        AppColors.availableSpots,
        AppColors.availableSpots.withValues(alpha: 0.25),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
