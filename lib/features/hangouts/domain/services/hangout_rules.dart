import 'package:praigo_hangout/core/constants/hangout_constants.dart';
import 'package:praigo_hangout/core/errors/hangout_exception.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';

// all business rules live here, away from widgets and storage
class HangoutRules {
  const HangoutRules._();

  // validate form fields before creating hangout
  static void validateCreateInput({
    required String title,
    required String location,
    required DateTime startTime,
    required int maxParticipants,
    DateTime? referenceTime,
  }) {
    final now = referenceTime ?? DateTime.now();

    if (title.trim().isEmpty) {
      throw const HangoutException(
        HangoutErrorCode.invalidInput,
        'Hangout title is required.',
      );
    }

    if (location.trim().isEmpty) {
      throw const HangoutException(
        HangoutErrorCode.invalidInput,
        'Location is required.',
      );
    }

    if (!startTime.isAfter(now)) {
      throw const HangoutException(
        HangoutErrorCode.invalidInput,
        'Start time must be in the future.',
      );
    }

    if (maxParticipants <= 0) {
      throw const HangoutException(
        HangoutErrorCode.invalidInput,
        'Maximum participants must be greater than zero.',
      );
    }

    if (maxParticipants > HangoutConstants.maxAllowedParticipants) {
      throw const HangoutException(
        HangoutErrorCode.invalidInput,
        'Maximum participants cannot exceed '
        '${HangoutConstants.maxAllowedParticipants}.',
      );
    }
  }

  // creator gets added automatically as first participant (count = 1)
  static Hangout createHangout({
    required String id,
    required String title,
    required String location,
    required DateTime startTime,
    required int maxParticipants,
    required String creatorId,
    DateTime? referenceTime,
  }) {
    validateCreateInput(
      title: title,
      location: location,
      startTime: startTime,
      maxParticipants: maxParticipants,
      referenceTime: referenceTime,
    );

    return Hangout(
      id: id,
      title: title.trim(),
      location: location.trim(),
      startTime: startTime,
      maxParticipants: maxParticipants,
      creatorId: creatorId,
      participantIds: [creatorId],
    );
  }

  // check duplicate and full before adding user
  static Hangout joinHangout({
    required Hangout hangout,
    required String userId,
  }) {
    if (hangout.hasParticipant(userId)) {
      throw const HangoutException(
        HangoutErrorCode.alreadyJoined,
        'You have already joined this hangout.',
      );
    }

    if (hangout.isFull) {
      throw const HangoutException(
        HangoutErrorCode.hangoutFull,
        'This hangout is already full.',
      );
    }

    return hangout.copyWith(
      participantIds: [...hangout.participantIds, userId],
    );
  }

  // remove user if they are in the list, frees up 1 spot
  static Hangout leaveHangout({
    required Hangout hangout,
    required String userId,
  }) {
    if (!hangout.hasParticipant(userId)) {
      throw const HangoutException(
        HangoutErrorCode.notJoined,
        'You have not joined this hangout.',
      );
    }

    final updatedParticipants = hangout.participantIds
        .where((id) => id != userId)
        .toList(growable: false);

    return hangout.copyWith(participantIds: updatedParticipants);
  }

  // keep only hangouts starting between now and now + window, earliest first
  static List<Hangout> filterAndSortUpcoming(
    List<Hangout> hangouts, {
    required Duration window,
    DateTime? referenceTime,
  }) {
    final now = referenceTime ?? DateTime.now();
    final cutoff = now.add(window);

    final upcoming = hangouts.where((hangout) {
      final startsAtOrAfterNow = !hangout.startTime.isBefore(now);
      final startsWithinWindow = !hangout.startTime.isAfter(cutoff);
      return startsAtOrAfterNow && startsWithinWindow;
    }).toList();

    upcoming.sort((a, b) {
      final timeComparison = a.startTime.compareTo(b.startTime);
      if (timeComparison != 0) return timeComparison;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });

    return List<Hangout>.unmodifiable(upcoming);
  }
}
