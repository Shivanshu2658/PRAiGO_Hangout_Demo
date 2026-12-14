import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:praigo_hangout/core/errors/hangout_exception.dart';
import 'package:praigo_hangout/features/hangouts/application/hangout_providers.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/user_identity.dart';
import 'package:praigo_hangout/features/hangouts/domain/repositories/hangout_repository.dart';
import 'package:praigo_hangout/features/hangouts/domain/services/hangout_rules.dart';

class _FakeHangoutRepository implements HangoutRepository {
  _FakeHangoutRepository(this._hangouts);

  final List<Hangout> _hangouts;
  static const _user = UserIdentity(
    id: 'student_test',
    displayName: 'Test Student',
  );

  @override
  Future<UserIdentity> getCurrentUser() async => _user;

  @override
  Future<List<Hangout>> getAllHangouts() async => List.unmodifiable(_hangouts);

  @override
  Future<List<Hangout>> getUpcomingHangouts({
    required Duration window,
    DateTime? referenceTime,
  }) async {
    return HangoutRules.filterAndSortUpcoming(
      _hangouts,
      window: window,
      referenceTime: referenceTime,
    );
  }

  @override
  Future<Hangout> createHangout({
    required String title,
    required String location,
    required DateTime startTime,
    required int maxParticipants,
  }) async {
    final created = HangoutRules.createHangout(
      id: 'created_${_hangouts.length + 1}',
      title: title,
      location: location,
      startTime: startTime,
      maxParticipants: maxParticipants,
      creatorId: _user.id,
    );
    _hangouts.add(created);
    return created;
  }

  @override
  Future<Hangout> joinHangout(String hangoutId) async {
    final index = _hangouts.indexWhere((h) => h.id == hangoutId);
    final updated = HangoutRules.joinHangout(
      hangout: _hangouts[index],
      userId: _user.id,
    );
    _hangouts[index] = updated;
    return updated;
  }

  @override
  Future<Hangout> leaveHangout(String hangoutId) async {
    final index = _hangouts.indexWhere((h) => h.id == hangoutId);
    final updated = HangoutRules.leaveHangout(
      hangout: _hangouts[index],
      userId: _user.id,
    );
    _hangouts[index] = updated;
    return updated;
  }
}

void main() {
  test(
    'HangoutFeedNotifier updates state immediately on create, join, leave',
    () async {
      final now = DateTime.now();
      final fakeRepo = _FakeHangoutRepository([
        Hangout(
          id: 'h_open',
          title: 'Chai Break',
          location: 'Canteen',
          startTime: now.add(const Duration(minutes: 30)),
          maxParticipants: 3,
          creatorId: 'other_1',
          participantIds: const ['other_1'],
        ),
        Hangout(
          id: 'h_full',
          title: 'Full Football',
          location: 'Turf',
          startTime: now.add(const Duration(minutes: 45)),
          maxParticipants: 2,
          creatorId: 'other_1',
          participantIds: const ['other_1', 'other_2'],
        ),
      ]);

      final container = ProviderContainer(
        overrides: [hangoutRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      final initialState = await container.read(hangoutFeedProvider.future);
      expect(initialState.hangouts.length, 2);
      expect(initialState.hangouts.first.id, 'h_open');

      // Join updates remaining spots immediately
      await container.read(hangoutFeedProvider.notifier).joinHangout('h_open');
      final afterJoin = container.read(hangoutFeedProvider).requireValue;
      final joinedCard = afterJoin.hangouts.firstWhere((h) => h.id == 'h_open');
      expect(joinedCard.currentParticipants, 2);
      expect(joinedCard.remainingSpots, 1);
      expect(afterJoin.busyHangoutIds, isEmpty);

      // Leave frees up one spot immediately
      await container.read(hangoutFeedProvider.notifier).leaveHangout('h_open');
      final afterLeave = container.read(hangoutFeedProvider).requireValue;
      final leftCard = afterLeave.hangouts.firstWhere((h) => h.id == 'h_open');
      expect(leftCard.currentParticipants, 1);
      expect(leftCard.remainingSpots, 2);

      // Joining full hangout throws and leaves state clean
      await expectLater(
        container.read(hangoutFeedProvider.notifier).joinHangout('h_full'),
        throwsA(
          isA<HangoutException>().having(
            (e) => e.code,
            'code',
            HangoutErrorCode.hangoutFull,
          ),
        ),
      );
      expect(
        container.read(hangoutFeedProvider).requireValue.busyHangoutIds,
        isEmpty,
      );

      // Creating a hangout adds it to feed immediately with creator included
      await container
          .read(hangoutFeedProvider.notifier)
          .createHangout(
            title: 'Quick Study',
            location: 'Library',
            startTime: now.add(const Duration(minutes: 15)),
            maxParticipants: 4,
          );
      final afterCreate = container.read(hangoutFeedProvider).requireValue;
      expect(afterCreate.hangouts.length, 3);
      expect(afterCreate.hangouts.first.title, 'Quick Study');
      expect(afterCreate.hangouts.first.currentParticipants, 1);
    },
  );
}
