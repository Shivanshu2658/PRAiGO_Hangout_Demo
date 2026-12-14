import 'package:praigo_hangout/core/errors/hangout_exception.dart';
import 'package:praigo_hangout/features/hangouts/data/datasources/hangout_local_datasource.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/user_identity.dart';
import 'package:praigo_hangout/features/hangouts/domain/repositories/hangout_repository.dart';
import 'package:praigo_hangout/features/hangouts/domain/services/hangout_rules.dart';

// local repo that wires HangoutRules with SharedPreferences storage
class LocalHangoutRepository implements HangoutRepository {
  LocalHangoutRepository(this._dataSource);

  final HangoutLocalDataSource _dataSource;
  int _idSequence = 0;

  @override
  Future<UserIdentity> getCurrentUser() {
    return _dataSource.getOrCreateCurrentUser();
  }

  @override
  Future<List<Hangout>> getAllHangouts() {
    return _dataSource.loadHangouts();
  }

  @override
  Future<List<Hangout>> getUpcomingHangouts({
    required Duration window,
    DateTime? referenceTime,
  }) async {
    final all = await _dataSource.loadHangouts();
    return HangoutRules.filterAndSortUpcoming(
      all,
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
    final user = await _dataSource.getOrCreateCurrentUser();
    final existing = await _dataSource.loadHangouts();

    final newId =
        'hangout_${DateTime.now().microsecondsSinceEpoch}_${_idSequence++}';
    final created = HangoutRules.createHangout(
      id: newId,
      title: title,
      location: location,
      startTime: startTime,
      maxParticipants: maxParticipants,
      creatorId: user.id,
    );

    final updated = [...existing, created];
    await _dataSource.saveHangouts(updated);
    return created;
  }

  @override
  Future<Hangout> joinHangout(String hangoutId) async {
    return _mutateHangout(
      hangoutId,
      (hangout, userId) =>
          HangoutRules.joinHangout(hangout: hangout, userId: userId),
    );
  }

  @override
  Future<Hangout> leaveHangout(String hangoutId) async {
    return _mutateHangout(
      hangoutId,
      (hangout, userId) =>
          HangoutRules.leaveHangout(hangout: hangout, userId: userId),
    );
  }

  Future<Hangout> _mutateHangout(
    String hangoutId,
    Hangout Function(Hangout hangout, String userId) transform,
  ) async {
    final user = await _dataSource.getOrCreateCurrentUser();
    final hangouts = await _dataSource.loadHangouts();

    final index = hangouts.indexWhere((h) => h.id == hangoutId);
    if (index == -1) {
      throw const HangoutException(
        HangoutErrorCode.notFound,
        'Hangout could not be found.',
      );
    }

    final updatedHangout = transform(hangouts[index], user.id);
    final updatedList = List<Hangout>.of(hangouts);
    updatedList[index] = updatedHangout;

    await _dataSource.saveHangouts(updatedList);
    return updatedHangout;
  }
}
