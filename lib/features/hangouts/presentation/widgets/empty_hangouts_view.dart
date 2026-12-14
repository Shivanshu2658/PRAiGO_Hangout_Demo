import 'package:flutter/material.dart';
import 'package:praigo_hangout/core/constants/app_colors.dart';

// shown when no hangouts match the selected hours window
class EmptyHangoutsView extends StatelessWidget {
  const EmptyHangoutsView({
    super.key,
    required this.windowHours,
    required this.onCreateTap,
    this.onExpandWindowTap,
  });

  final int windowHours;
  final VoidCallback onCreateTap;
  final VoidCallback? onExpandWindowTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.coffee_rounded,
                  size: 34,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Quiet on campus right now',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.headingText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'No hangouts are scheduled in the next $windowHours hours. '
                'Be the first to start a chai break, study session, or game.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryText,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: onCreateTap,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Start a Hangout'),
                  ),
                  if (onExpandWindowTap != null)
                    OutlinedButton.icon(
                      onPressed: onExpandWindowTap,
                      icon: const Icon(Icons.schedule_rounded),
                      label: const Text('Show next 24h'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
