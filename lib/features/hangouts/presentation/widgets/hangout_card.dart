import 'package:flutter/material.dart';
import 'package:praigo_hangout/core/constants/app_colors.dart';
import 'package:praigo_hangout/core/utils/date_time_formatter.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/presentation/widgets/hangout_status_badge.dart';

// hangout card with title, time, spots and join/leave button
class HangoutCard extends StatelessWidget {
  const HangoutCard({
    super.key,
    required this.hangout,
    required this.currentUserId,
    required this.isBusy,
    required this.onJoin,
    required this.onLeave,
  });

  final Hangout hangout;
  final String currentUserId;
  final bool isBusy;
  final VoidCallback onJoin;
  final VoidCallback onLeave;

  HangoutVisualState get _visualState {
    if (hangout.hasParticipant(currentUserId)) {
      return HangoutVisualState.joined;
    }
    if (hangout.isFull) {
      return HangoutVisualState.full;
    }
    if (hangout.remainingSpots <= 2) {
      return HangoutVisualState.almostFull;
    }
    return HangoutVisualState.available;
  }

  @override
  Widget build(BuildContext context) {
    final visualState = _visualState;
    final textTheme = Theme.of(context).textTheme;
    final isJoined = visualState == HangoutVisualState.joined;
    final isFull = visualState == HangoutVisualState.full;

    final borderColor = switch (visualState) {
      HangoutVisualState.joined => AppColors.primaryGreen.withValues(
        alpha: 0.55,
      ),
      HangoutVisualState.full => AppColors.fullHangout.withValues(alpha: 0.4),
      HangoutVisualState.almostFull => AppColors.almostFull.withValues(
        alpha: 0.55,
      ),
      HangoutVisualState.available => AppColors.border,
    };

    final cardColor = switch (visualState) {
      HangoutVisualState.joined => Color.alphaBlend(
        AppColors.primaryGreen.withValues(alpha: 0.04),
        AppColors.cardSurface,
      ),
      HangoutVisualState.full => Color.alphaBlend(
        AppColors.fullHangout.withValues(alpha: 0.04),
        AppColors.cardSurface,
      ),
      HangoutVisualState.almostFull ||
      HangoutVisualState.available => AppColors.cardSurface,
    };

    final capacityRatio = hangout.maxParticipants > 0
        ? (hangout.currentParticipants / hangout.maxParticipants).clamp(
            0.0,
            1.0,
          )
        : 0.0;

    final progressColor = switch (visualState) {
      HangoutVisualState.joined => AppColors.primaryGreen,
      HangoutVisualState.full => AppColors.fullHangout,
      HangoutVisualState.almostFull => AppColors.almostFull,
      HangoutVisualState.available => AppColors.availableSpots,
    };

    final timeLabelColor = switch (visualState) {
      HangoutVisualState.full => AppColors.fullHangout,
      HangoutVisualState.almostFull => AppColors.almostFull,
      HangoutVisualState.joined ||
      HangoutVisualState.available => AppColors.primaryGreen,
    };

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: isJoined ? 1.5 : 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.headingText.withValues(
              alpha: isFull ? 0.02 : 0.04,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateTimeFormatter.formatRelativeStart(
                          hangout.startTime,
                        ).toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: timeLabelColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hangout.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isFull
                              ? AppColors.secondaryText
                              : AppColors.headingText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                HangoutStatusBadge(
                  visualState: visualState,
                  remainingSpots: hangout.remainingSpots,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _InfoRow(icon: Icons.location_on_outlined, label: hangout.location),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: DateTimeFormatter.formatDateTime(hangout.startTime),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: capacityRatio,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${hangout.currentParticipants} / '
                        '${hangout.maxParticipants} going',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.headingText,
                        ),
                      ),
                      Text(
                        hangout.remainingSpots == 0
                            ? '0 spots remaining'
                            : hangout.remainingSpots == 1
                            ? '1 spot remaining'
                            : '${hangout.remainingSpots} spots remaining',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _ActionButton(
                  visualState: visualState,
                  isBusy: isBusy,
                  onJoin: onJoin,
                  onLeave: onLeave,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.secondaryText),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.secondaryText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.visualState,
    required this.isBusy,
    required this.onJoin,
    required this.onLeave,
  });

  final HangoutVisualState visualState;
  final bool isBusy;
  final VoidCallback onJoin;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    if (isBusy) {
      return const SizedBox(
        width: 96,
        height: 42,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primaryGreen,
            ),
          ),
        ),
      );
    }

    return switch (visualState) {
      HangoutVisualState.joined => OutlinedButton.icon(
        onPressed: onLeave,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryGreen,
          side: const BorderSide(color: AppColors.primaryGreen),
        ),
        icon: const Icon(Icons.logout_rounded, size: 16),
        label: const Text('Leave'),
      ),
      HangoutVisualState.full => FilledButton(
        onPressed: null,
        child: const Text('Full'),
      ),
      HangoutVisualState.almostFull ||
      HangoutVisualState.available => FilledButton.icon(
        onPressed: onJoin,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('Join'),
      ),
    };
  }
}
