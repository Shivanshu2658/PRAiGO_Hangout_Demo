import 'package:flutter_test/flutter_test.dart';
import 'package:praigo_hangout/core/errors/hangout_exception.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/domain/services/hangout_rules.dart';

void main() {
  final referenceNow = DateTime(2026, 12, 14, 12, 0);

  Hangout buildHangout({
    String id = 'h1',
    String title = 'Chai Break',
    String location = 'Central Canteen',
    DateTime? startTime,
    int maxParticipants = 4,
    String creatorId = 'user_creator',
    List<String> participantIds = const ['user_creator'],
  }) {
    return Hangout(
      id: id,
      title: title,
      location: location,
      startTime: startTime ?? referenceNow.add(const Duration(minutes: 30)),
      maxParticipants: maxParticipants,
      creatorId: creatorId,
      participantIds: participantIds,
    );
  }

  group('HangoutRules.createHangout', () {
    test('includes creator as the first participant with count 1', () {
      final hangout = HangoutRules.createHangout(
        id: 'h_new',
        title: '  Pickup Football  ',
        location: '  Main Turf  ',
        startTime: referenceNow.add(const Duration(hours: 1)),
        maxParticipants: 10,
        creatorId: 'student_1',
        referenceTime: referenceNow,
      );

      expect(hangout.title, 'Pickup Football');
      expect(hangout.location, 'Main Turf');
      expect(hangout.creatorId, 'student_1');
      expect(hangout.participantIds, ['student_1']);
      expect(hangout.currentParticipants, 1);
      expect(hangout.remainingSpots, 9);
    });

    test(
      'rejects empty title, empty location, past time, and zero capacity',
      () {
        expect(
          () => HangoutRules.createHangout(
            id: 'h1',
            title: '   ',
            location: 'Library',
            startTime: referenceNow.add(const Duration(minutes: 20)),
            maxParticipants: 4,
            creatorId: 'u1',
            referenceTime: referenceNow,
          ),
          throwsA(
            isA<HangoutException>().having(
              (e) => e.code,
              'code',
              HangoutErrorCode.invalidInput,
            ),
          ),
        );

        expect(
          () => HangoutRules.createHangout(
            id: 'h1',
            title: 'Study',
            location: '',
            startTime: referenceNow.add(const Duration(minutes: 20)),
            maxParticipants: 4,
            creatorId: 'u1',
            referenceTime: referenceNow,
          ),
          throwsA(isA<HangoutException>()),
        );

        expect(
          () => HangoutRules.createHangout(
            id: 'h1',
            title: 'Study',
            location: 'Library',
            startTime: referenceNow.subtract(const Duration(minutes: 1)),
            maxParticipants: 4,
            creatorId: 'u1',
            referenceTime: referenceNow,
          ),
          throwsA(isA<HangoutException>()),
        );

        expect(
          () => HangoutRules.createHangout(
            id: 'h1',
            title: 'Study',
            location: 'Library',
            startTime: referenceNow.add(const Duration(minutes: 20)),
            maxParticipants: 0,
            creatorId: 'u1',
            referenceTime: referenceNow,
          ),
          throwsA(isA<HangoutException>()),
        );
      },
    );
  });

  group('HangoutRules.joinHangout', () {
    test('successfully joins an available hangout and updates spots', () {
      final hangout = buildHangout(
        maxParticipants: 4,
        participantIds: ['user_creator', 'user_2'],
      );

      final updated = HangoutRules.joinHangout(
        hangout: hangout,
        userId: 'user_3',
      );

      expect(updated.currentParticipants, 3);
      expect(updated.remainingSpots, 1);
      expect(updated.hasParticipant('user_3'), isTrue);
      expect(updated.isFull, isFalse);
    });

    test('rejects join when the hangout is full', () {
      final hangout = buildHangout(
        maxParticipants: 2,
        participantIds: ['user_1', 'user_2'],
      );

      expect(hangout.isFull, isTrue);
      expect(
        () => HangoutRules.joinHangout(hangout: hangout, userId: 'user_3'),
        throwsA(
          isA<HangoutException>().having(
            (e) => e.code,
            'code',
            HangoutErrorCode.hangoutFull,
          ),
        ),
      );
      expect(hangout.currentParticipants, 2);
    });

    test('prevents duplicate joins by the same user', () {
      final hangout = buildHangout(
        maxParticipants: 5,
        participantIds: ['user_creator', 'user_2'],
      );

      expect(
        () => HangoutRules.joinHangout(hangout: hangout, userId: 'user_2'),
        throwsA(
          isA<HangoutException>().having(
            (e) => e.code,
            'code',
            HangoutErrorCode.alreadyJoined,
          ),
        ),
      );
      expect(hangout.currentParticipants, 2);
    });

    test('verifies capacity is never exceeded across sequential joins', () {
      var hangout = buildHangout(
        maxParticipants: 3,
        participantIds: ['user_1'],
      );

      hangout = HangoutRules.joinHangout(hangout: hangout, userId: 'user_2');
      hangout = HangoutRules.joinHangout(hangout: hangout, userId: 'user_3');

      expect(hangout.currentParticipants, 3);
      expect(hangout.remainingSpots, 0);
      expect(hangout.isFull, isTrue);

      expect(
        () => HangoutRules.joinHangout(hangout: hangout, userId: 'user_4'),
        throwsA(isA<HangoutException>()),
      );
      expect(hangout.currentParticipants, 3);
    });
  });

  group('HangoutRules.leaveHangout', () {
    test('successfully leaves a hangout and frees up one spot', () {
      final hangout = buildHangout(
        maxParticipants: 3,
        participantIds: ['user_1', 'user_2', 'user_3'],
      );

      expect(hangout.isFull, isTrue);

      final updated = HangoutRules.leaveHangout(
        hangout: hangout,
        userId: 'user_2',
      );

      expect(updated.currentParticipants, 2);
      expect(updated.remainingSpots, 1);
      expect(updated.isFull, isFalse);
      expect(updated.hasParticipant('user_2'), isFalse);
    });

    test('prevents negative participant counts when leaving', () {
      final singleParticipantHangout = buildHangout(
        maxParticipants: 3,
        participantIds: ['user_1'],
      );

      final emptyHangout = HangoutRules.leaveHangout(
        hangout: singleParticipantHangout,
        userId: 'user_1',
      );

      expect(emptyHangout.currentParticipants, 0);
      expect(emptyHangout.remainingSpots, 3);

      expect(
        () =>
            HangoutRules.leaveHangout(hangout: emptyHangout, userId: 'user_1'),
        throwsA(
          isA<HangoutException>().having(
            (e) => e.code,
            'code',
            HangoutErrorCode.notJoined,
          ),
        ),
      );
      expect(emptyHangout.currentParticipants, greaterThanOrEqualTo(0));
    });
  });

  group('HangoutRules.filterAndSortUpcoming', () {
    test('filters to upcoming window and sorts earliest first', () {
      final past = buildHangout(
        id: 'past',
        startTime: referenceNow.subtract(const Duration(minutes: 5)),
      );
      final later = buildHangout(
        id: 'later',
        startTime: referenceNow.add(const Duration(hours: 4)),
      );
      final soonest = buildHangout(
        id: 'soonest',
        startTime: referenceNow.add(const Duration(minutes: 15)),
      );
      final outsideWindow = buildHangout(
        id: 'outside',
        startTime: referenceNow.add(const Duration(hours: 8)),
      );

      final result = HangoutRules.filterAndSortUpcoming(
        [later, outsideWindow, past, soonest],
        window: const Duration(hours: 6),
        referenceTime: referenceNow,
      );

      expect(result.map((h) => h.id).toList(), ['soonest', 'later']);
    });
  });
}
