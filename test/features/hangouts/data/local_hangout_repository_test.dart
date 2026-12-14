import 'package:flutter_test/flutter_test.dart';
import 'package:praigo_hangout/features/hangouts/data/datasources/hangout_local_datasource.dart';
import 'package:praigo_hangout/features/hangouts/data/repositories/local_hangout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'seeds sample data on first launch and persists mutations across restarts',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final repo1 = LocalHangoutRepository(HangoutLocalDataSource(prefs));

      final user = await repo1.getCurrentUser();
      final initialHangouts = await repo1.getAllHangouts();
      expect(initialHangouts, isNotEmpty);

      // Create a new hangout
      final created = await repo1.createHangout(
        title: 'Evening Sketching',
        location: 'Art Lawn',
        startTime: DateTime.now().add(const Duration(hours: 2)),
        maxParticipants: 5,
      );
      expect(created.participantIds, [user.id]);

      // Join an available sample hangout
      final availableSample = initialHangouts.firstWhere(
        (h) => !h.isFull && !h.hasParticipant(user.id),
      );
      final joined = await repo1.joinHangout(availableSample.id);
      expect(joined.hasParticipant(user.id), isTrue);

      // Simulate app restart with a fresh repository instance reading same prefs
      final repo2 = LocalHangoutRepository(HangoutLocalDataSource(prefs));
      final reloadedHangouts = await repo2.getAllHangouts();

      expect(reloadedHangouts.any((h) => h.id == created.id), isTrue);
      final reloadedJoined = reloadedHangouts.firstWhere(
        (h) => h.id == availableSample.id,
      );
      expect(reloadedJoined.hasParticipant(user.id), isTrue);
      expect(reloadedJoined.currentParticipants, joined.currentParticipants);

      // Leave and verify persistence
      final left = await repo2.leaveHangout(availableSample.id);
      expect(left.hasParticipant(user.id), isFalse);
      expect(left.currentParticipants, availableSample.currentParticipants);
    },
  );
}
