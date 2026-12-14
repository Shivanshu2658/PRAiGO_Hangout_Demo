import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:praigo_hangout/core/constants/app_colors.dart';
import 'package:praigo_hangout/core/constants/hangout_constants.dart';
import 'package:praigo_hangout/core/errors/hangout_exception.dart';
import 'package:praigo_hangout/features/hangouts/application/hangout_providers.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/presentation/widgets/create_hangout_sheet.dart';
import 'package:praigo_hangout/features/hangouts/presentation/widgets/empty_hangouts_view.dart';
import 'package:praigo_hangout/features/hangouts/presentation/widgets/hangout_card.dart';

// home screen showing upcoming hangouts
class HangoutFeedScreen extends ConsumerWidget {
  const HangoutFeedScreen({super.key});

  Future<void> _openCreateSheet(BuildContext context) async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const CreateHangoutSheet(),
    );

    if (created == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              "Hangout created! You're in as the first participant.",
            ),
          ),
        );
    }
  }

  Future<void> _handleJoin(
    BuildContext context,
    WidgetRef ref,
    Hangout hangout,
  ) async {
    try {
      await ref.read(hangoutFeedProvider.notifier).joinHangout(hangout.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Joined "${hangout.title}"')));
    } on HangoutException catch (error) {
      if (!context.mounted) return;
      _showErrorSnackBar(context, error.message);
    } catch (_) {
      if (!context.mounted) return;
      _showErrorSnackBar(context, 'Could not join hangout. Please try again.');
    }
  }

  Future<void> _handleLeave(
    BuildContext context,
    WidgetRef ref,
    Hangout hangout,
  ) async {
    try {
      await ref.read(hangoutFeedProvider.notifier).leaveHangout(hangout.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Left "${hangout.title}"')));
    } on HangoutException catch (error) {
      if (!context.mounted) return;
      _showErrorSnackBar(context, error.message);
    } catch (_) {
      if (!context.mounted) return;
      _showErrorSnackBar(context, 'Could not leave hangout. Please try again.');
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.fullHangout,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(hangoutFeedProvider);
    final windowHours = ref.watch(upcomingWindowHoursProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.groups_rounded,
                color: AppColors.buttonText,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'PRAiGO',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: AppColors.headingText,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => _openCreateSheet(context),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: const Text('Start'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSheet(context),
        backgroundColor: AppColors.createButton,
        foregroundColor: AppColors.buttonText,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Create Hangout',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth >= 640 ? 24.0 : 16.0;
          final isWide = constraints.maxWidth >= 640;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(hangoutFeedProvider.notifier).refresh(),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8,
                        horizontalPadding,
                        12,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _FeedHeader(
                          windowHours: windowHours,
                          onSelectWindow: (hours) {
                            ref
                                .read(upcomingWindowHoursProvider.notifier)
                                .setWindowHours(hours);
                          },
                        ),
                      ),
                    ),
                    feedAsync.when(
                      loading: () => const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 12),
                              Text('Loading campus hangouts...'),
                            ],
                          ),
                        ),
                      ),
                      error: (error, _) => SliverFillRemaining(
                        hasScrollBody: false,
                        child: _FeedErrorView(
                          message: error is HangoutException
                              ? error.message
                              : 'Something went wrong loading hangouts.',
                          onRetry: () =>
                              ref.read(hangoutFeedProvider.notifier).refresh(),
                        ),
                      ),
                      data: (feedState) {
                        if (feedState.hangouts.isEmpty) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyHangoutsView(
                              windowHours: windowHours,
                              onCreateTap: () => _openCreateSheet(context),
                              onExpandWindowTap: windowHours < 24
                                  ? () => ref
                                        .read(
                                          upcomingWindowHoursProvider.notifier,
                                        )
                                        .setWindowHours(24)
                                  : null,
                            ),
                          );
                        }

                        if (isWide) {
                          return SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              4,
                              horizontalPadding,
                              96,
                            ),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 14,
                                    crossAxisSpacing: 14,
                                    mainAxisExtent: 236,
                                  ),
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final hangout = feedState.hangouts[index];
                                return HangoutCard(
                                  hangout: hangout,
                                  currentUserId: feedState.currentUserId,
                                  isBusy: feedState.isBusy(hangout.id),
                                  onJoin: () =>
                                      _handleJoin(context, ref, hangout),
                                  onLeave: () =>
                                      _handleLeave(context, ref, hangout),
                                );
                              }, childCount: feedState.hangouts.length),
                            ),
                          );
                        }

                        return SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            4,
                            horizontalPadding,
                            96,
                          ),
                          sliver: SliverList.separated(
                            itemCount: feedState.hangouts.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              final hangout = feedState.hangouts[index];
                              return HangoutCard(
                                hangout: hangout,
                                currentUserId: feedState.currentUserId,
                                isBusy: feedState.isBusy(hangout.id),
                                onJoin: () =>
                                    _handleJoin(context, ref, hangout),
                                onLeave: () =>
                                    _handleLeave(context, ref, hangout),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeedHeader extends StatelessWidget {
  const _FeedHeader({required this.windowHours, required this.onSelectWindow});

  final int windowHours;
  final ValueChanged<int> onSelectWindow;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Happening on campus',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.headingText,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Jump into a spontaneous plan in the next $windowHours hours.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: HangoutConstants.availableWindowHours.map((hours) {
              final selected = hours == windowHours;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('Next ${hours}h'),
                  selected: selected,
                  onSelected: (_) => onSelectWindow(hours),
                  backgroundColor: AppColors.cardSurface,
                  selectedColor: AppColors.primaryGreen.withValues(alpha: 0.14),
                  labelStyle: TextStyle(
                    color: selected
                        ? AppColors.primaryGreen
                        : AppColors.secondaryText,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primaryGreen : AppColors.border,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _FeedErrorView extends StatelessWidget {
  const _FeedErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 44,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
