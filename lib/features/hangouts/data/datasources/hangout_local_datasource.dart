import 'dart:convert';

import 'package:praigo_hangout/core/errors/hangout_exception.dart';
import 'package:praigo_hangout/features/hangouts/data/datasources/sample_hangouts.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';
import 'package:praigo_hangout/features/hangouts/domain/models/user_identity.dart';
import 'package:shared_preferences/shared_preferences.dart';

// saves and loads hangouts + user info from SharedPreferences
class HangoutLocalDataSource {
  HangoutLocalDataSource(this._prefs);

  static const String _hangoutsKey = 'praigo_hangouts_v1';
  static const String _initializedKey = 'praigo_hangouts_initialized_v1';
  static const String _currentUserKey = 'praigo_current_user_v1';

  final SharedPreferences _prefs;

  // get saved user or make a default one on first open
  Future<UserIdentity> getOrCreateCurrentUser() async {
    try {
      final raw = _prefs.getString(_currentUserKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return UserIdentity.fromJson(decoded);
      }

      const defaultUser = UserIdentity(
        id: 'student_you',
        displayName: 'You (Campus Student)',
      );
      await _prefs.setString(_currentUserKey, jsonEncode(defaultUser.toJson()));
      return defaultUser;
    } catch (error) {
      throw HangoutException(
        HangoutErrorCode.persistenceFailure,
        'Failed to load user identity: $error',
      );
    }
  }

  // load hangouts, only seed sample data if nothing is saved yet
  Future<List<Hangout>> loadHangouts() async {
    try {
      final isInitialized = _prefs.getBool(_initializedKey) ?? false;
      if (!isInitialized) {
        final seeded = SampleHangouts.createInitial();
        await saveHangouts(seeded);
        await _prefs.setBool(_initializedKey, true);
        return seeded;
      }

      final raw = _prefs.getString(_hangoutsKey);
      if (raw == null || raw.isEmpty) {
        return const [];
      }

      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Hangout.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (error) {
      throw HangoutException(
        HangoutErrorCode.persistenceFailure,
        'Failed to load hangouts: $error',
      );
    }
  }

  // write full hangout list back as json string
  Future<void> saveHangouts(List<Hangout> hangouts) async {
    try {
      final encoded = jsonEncode(hangouts.map((h) => h.toJson()).toList());
      final saved = await _prefs.setString(_hangoutsKey, encoded);
      if (!saved) {
        throw const HangoutException(
          HangoutErrorCode.persistenceFailure,
          'Could not persist hangouts to local storage.',
        );
      }
    } catch (error) {
      if (error is HangoutException) rethrow;
      throw HangoutException(
        HangoutErrorCode.persistenceFailure,
        'Failed to save hangouts: $error',
      );
    }
  }
}
