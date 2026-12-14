import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';

// dummy campus hangouts for first app launch
class SampleHangouts {
  const SampleHangouts._();

  static List<Hangout> createInitial({DateTime? referenceTime}) {
    final now = referenceTime ?? DateTime.now();

    return [
      Hangout(
        id: 'sample_chai_20m',
        title: 'Chai & Samosas Break',
        location: 'Central Canteen Lawn',
        startTime: now.add(const Duration(minutes: 20)),
        maxParticipants: 6,
        creatorId: 'student_aarav',
        participantIds: const [
          'student_aarav',
          'student_meera',
          'student_rohan',
        ],
      ),
      Hangout(
        id: 'sample_football_50m',
        title: 'Pickup 5v5 Football',
        location: 'Main Sports Turf',
        startTime: now.add(const Duration(minutes: 50)),
        maxParticipants: 10,
        creatorId: 'student_kabir',
        participantIds: const [
          'student_kabir',
          'student_arjun',
          'student_dev',
          'student_neha',
          'student_zoya',
          'student_isha',
          'student_vikram',
          'student_tara',
          'student_aman',
          'student_riya',
        ],
      ),
      Hangout(
        id: 'sample_study_90m',
        title: 'Algorithms & System Design Study',
        location: 'Central Library • 2nd Floor',
        startTime: now.add(const Duration(hours: 1, minutes: 30)),
        maxParticipants: 5,
        creatorId: 'student_priya',
        participantIds: const ['student_priya', 'student_siddharth'],
      ),
      Hangout(
        id: 'sample_music_165m',
        title: 'Acoustic Jam & Sunset',
        location: 'Amphitheatre Steps',
        startTime: now.add(const Duration(hours: 2, minutes: 45)),
        maxParticipants: 8,
        creatorId: 'student_ananya',
        participantIds: const [
          'student_ananya',
          'student_kunal',
          'student_divya',
          'student_nikhil',
        ],
      ),
      Hangout(
        id: 'sample_badminton_255m',
        title: 'Doubles Badminton Match',
        location: 'Indoor Sports Complex • Court 2',
        startTime: now.add(const Duration(hours: 4, minutes: 15)),
        maxParticipants: 4,
        creatorId: 'student_rahul',
        participantIds: const ['student_rahul', 'student_sneha'],
      ),
      Hangout(
        id: 'sample_maggi_450m',
        title: 'Late-Night Maggi & Coffee Run',
        location: 'North Hostel Canteen',
        startTime: now.add(const Duration(hours: 7, minutes: 30)),
        maxParticipants: 6,
        creatorId: 'student_yash',
        participantIds: const ['student_yash', 'student_pooja'],
      ),
    ];
  }
}
