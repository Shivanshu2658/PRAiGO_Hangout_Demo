import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/user_identity.dart';

// repo interface so we can swap local storage with backend later if needed
abstract interface class HangoutRepository {
  Future<UserIdentity> getCurrentUser();

  Future<List<Hangout>> getAllHangouts();

  // returns only hangouts in the given time window, sorted earliest first
  Future<List<Hangout>> getUpcomingHangouts({
    required Duration window,
    DateTime? referenceTime,
  });

  // creates hangout and adds creator as first participant
  Future<Hangout> createHangout({
    required String title,
    required String location,
    required DateTime startTime,
    required int maxParticipants,
  });

  Future<Hangout> joinHangout(String hangoutId);

  Future<Hangout> leaveHangout(String hangoutId);
}
