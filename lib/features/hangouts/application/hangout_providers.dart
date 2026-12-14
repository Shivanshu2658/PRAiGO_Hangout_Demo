import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:praigo_hangout/core/constants/hangout_constants.dart';
import 'package:praigo_hangout/features/hangouts/data/datasources/hangout_local_datasource.dart';
import 'package:praigo_hangout/features/hangouts/data/repositories/local_hangout_repository.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/user_identity.dart';
import 'package:praigo_hangout/features/hangouts/domain/repositories/hangout_repository.dart';
import 'package:praigo_hangout/features/hangouts/domain/services/hangout_rules.dart';
import 'package:shared_preferences/shared_preferences.dart';

// override this in main.dart after SharedPreferences.getInstance() finishes
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

final hangoutLocalDataSourceProvider = Provider<HangoutLocalDataSource>((ref) {
  return HangoutLocalDataSource(ref.watch(sharedPreferencesProvider));
});

final hangoutRepositoryProvider = Provider<HangoutRepository>((ref) {
  return LocalHangoutRepository(ref.watch(hangoutLocalDataSourceProvider));
});

final currentUserProvider = FutureProvider<UserIdentity>((ref) {
  return ref.watch(hangoutRepositoryProvider).getCurrentUser();
});

// how many hours ahead to show in feed
class UpcomingWindowHoursNotifier extends Notifier<int> {
  @override
  int build() => HangoutConstants.defaultUpcomingWindow.inHours;

  void setWindowHours(int hours) {
    if (hours > 0 && state != hours) {
      state = hours;
    }
  }
}

final upcomingWindowHoursProvider =
    NotifierProvider<UpcomingWindowHoursNotifier, int>(
      UpcomingWindowHoursNotifier.new,
    );

// state object for feed screen
class HangoutFeedState {
  HangoutFeedState({
    required List<Hangout> hangouts,
    required this.currentUserId,
    Set<String> busyHangoutIds = const {},
  }) : hangouts = List<Hangout>.unmodifiable(hangouts),
       busyHangoutIds = Set<String>.unmodifiable(busyHangoutIds);

  final List<Hangout> hangouts;
  final String currentUserId;
  final Set<String> busyHangoutIds;

  bool isBusy(String hangoutId) => busyHangoutIds.contains(hangoutId);

  HangoutFeedState copyWith({
    List<Hangout>? hangouts,
    String? currentUserId,
    Set<String>? busyHangoutIds,
  }) {
    return HangoutFeedState(
      hangouts: hangouts ?? this.hangouts,
      currentUserId: currentUserId ?? this.currentUserId,
      busyHangoutIds: busyHangoutIds ?? this.busyHangoutIds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HangoutFeedState &&
        listEquals(other.hangouts, hangouts) &&
        other.currentUserId == currentUserId &&
        setEquals(other.busyHangoutIds, busyHangoutIds);
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(hangouts),
    currentUserId,
    Object.hashAll(busyHangoutIds),
  );
}

// main riverpod notifier for hangouts list and join/leave/create actions
class HangoutFeedNotifier extends AsyncNotifier<HangoutFeedState> {
  @override
  Future<HangoutFeedState> build() async {
    final repository = ref.watch(hangoutRepositoryProvider);
    final windowHours = ref.watch(upcomingWindowHoursProvider);

    final user = await repository.getCurrentUser();
    final hangouts = await repository.getUpcomingHangouts(
      window: Duration(hours: windowHours),
    );

    return HangoutFeedState(hangouts: hangouts, currentUserId: user.id);
  }

  // reload list from storage
  Future<void> refresh() async {
    final repository = ref.read(hangoutRepositoryProvider);
    final windowHours = ref.read(upcomingWindowHoursProvider);

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await repository.getCurrentUser();
      final hangouts = await repository.getUpcomingHangouts(
        window: Duration(hours: windowHours),
      );
      return HangoutFeedState(hangouts: hangouts, currentUserId: user.id);
    });
  }

  // save new hangout and update state right away so UI feels instant
  Future<Hangout> createHangout({
    required String title,
    required String location,
    required DateTime startTime,
    required int maxParticipants,
  }) async {
    final repository = ref.read(hangoutRepositoryProvider);
    final windowHours = ref.read(upcomingWindowHoursProvider);

    final created = await repository.createHangout(
      title: title,
      location: location,
      startTime: startTime,
      maxParticipants: maxParticipants,
    );

    final current = state.value;
    if (current != null) {
      final updatedList = HangoutRules.filterAndSortUpcoming([
        ...current.hangouts,
        created,
      ], window: Duration(hours: windowHours));
      state = AsyncData(current.copyWith(hangouts: updatedList));
    } else {
      await refresh();
    }

    return created;
  }

  Future<void> joinHangout(String hangoutId) async {
    await _runHangoutMutation(hangoutId, (repo) => repo.joinHangout(hangoutId));
  }

  Future<void> leaveHangout(String hangoutId) async {
    await _runHangoutMutation(
      hangoutId,
      (repo) => repo.leaveHangout(hangoutId),
    );
  }

  Future<void> _runHangoutMutation(
    String hangoutId,
    Future<Hangout> Function(HangoutRepository repo) action,
  ) async {
    final repository = ref.read(hangoutRepositoryProvider);
    final current = state.value;

    if (current != null) {
      state = AsyncData(
        current.copyWith(
          busyHangoutIds: {...current.busyHangoutIds, hangoutId},
        ),
      );
    }

    try {
      final updatedHangout = await action(repository);
      final latest = state.value;
      if (latest != null) {
        final updatedHangouts = latest.hangouts
            .map((h) => h.id == hangoutId ? updatedHangout : h)
            .toList(growable: false);
        final remainingBusy = Set<String>.from(latest.busyHangoutIds)
          ..remove(hangoutId);
        state = AsyncData(
          latest.copyWith(
            hangouts: updatedHangouts,
            busyHangoutIds: remainingBusy,
          ),
        );
      }
    } catch (error) {
      final latest = state.value;
      if (latest != null) {
        final remainingBusy = Set<String>.from(latest.busyHangoutIds)
          ..remove(hangoutId);
        state = AsyncData(latest.copyWith(busyHangoutIds: remainingBusy));
      }
      rethrow;
    }
  }
}

final hangoutFeedProvider =
    AsyncNotifierProvider<HangoutFeedNotifier, HangoutFeedState>(
      HangoutFeedNotifier.new,
    );
