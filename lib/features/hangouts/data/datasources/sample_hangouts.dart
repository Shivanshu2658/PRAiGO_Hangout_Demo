import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';

// simple everyday hangout list for first app launch
class SampleHangouts {
  const SampleHangouts._();

  static List<Hangout> createInitial({DateTime? referenceTime}) {
    final now = referenceTime ?? DateTime.now();

    return [
      Hangout(
        id: 'sample_tea_15m',
        title: 'Tea Break',
        location: 'Main Gate Canteen',
        startTime: now.add(const Duration(minutes: 15)),
        maxParticipants: 6,
        creatorId: 'user_1',
        participantIds: const ['user_1', 'user_2', 'user_3'],
      ),
      Hangout(
        id: 'sample_walk_35m',
        title: 'Walking on Road',
        location: 'Campus Main Road',
        startTime: now.add(const Duration(minutes: 35)),
        maxParticipants: 4,
        creatorId: 'user_4',
        participantIds: const ['user_4', 'user_5', 'user_6'],
      ),
      Hangout(
        id: 'sample_cards_55m',
        title: 'Playing Cards',
        location: 'Hostel A Common Room',
        startTime: now.add(const Duration(minutes: 55)),
        maxParticipants: 6,
        creatorId: 'user_7',
        participantIds: const [
          'user_7',
          'user_8',
          'user_9',
          'user_10',
          'user_11',
          'user_12',
        ],
      ),
      Hangout(
        id: 'sample_hostel_a_80m',
        title: 'Hostel A Meetup',
        location: 'Hostel A Lawn',
        startTime: now.add(const Duration(hours: 1, minutes: 20)),
        maxParticipants: 8,
        creatorId: 'user_13',
        participantIds: const ['user_13', 'user_14', 'user_15'],
      ),
      Hangout(
        id: 'sample_study_130m',
        title: 'Group Study',
        location: 'Library 2nd Floor',
        startTime: now.add(const Duration(hours: 2, minutes: 10)),
        maxParticipants: 5,
        creatorId: 'user_16',
        participantIds: const ['user_16', 'user_17', 'user_18'],
      ),
      Hangout(
        id: 'sample_football_210m',
        title: 'Football Game',
        location: 'Sports Ground',
        startTime: now.add(const Duration(hours: 3, minutes: 30)),
        maxParticipants: 10,
        creatorId: 'user_19',
        participantIds: const ['user_19', 'user_20', 'user_21', 'user_22'],
      ),
      Hangout(
        id: 'sample_dinner_285m',
        title: 'Dinner Together',
        location: 'Food Court',
        startTime: now.add(const Duration(hours: 4, minutes: 45)),
        maxParticipants: 6,
        creatorId: 'user_23',
        participantIds: const ['user_23', 'user_24', 'user_25', 'user_26'],
      ),
      Hangout(
        id: 'sample_coffee_450m',
        title: 'Coffee & Chat',
        location: 'Campus Cafe',
        startTime: now.add(const Duration(hours: 7, minutes: 30)),
        maxParticipants: 6,
        creatorId: 'user_27',
        participantIds: const ['user_27', 'user_28'],
      ),
    ];
  }
}
