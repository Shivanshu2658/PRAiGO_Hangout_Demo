import 'package:praigo_hangout/features/hangouts/domain/models/hangout.dart';

// simple everyday campus hangouts for first app launch
class SampleHangouts {
  const SampleHangouts._();

  static List<Hangout> createInitial({DateTime? referenceTime}) {
    final now = referenceTime ?? DateTime.now();

    return [
      Hangout(
        id: 'sample_chai_15m',
        title: 'Chai at Tapri',
        location: 'Main Gate Tea Stall',
        startTime: now.add(const Duration(minutes: 15)),
        maxParticipants: 6,
        creatorId: 'student_aarav',
        participantIds: const [
          'student_aarav',
          'student_meera',
          'student_rohan',
        ],
      ),
      Hangout(
        id: 'sample_walk_35m',
        title: 'Walking on Ring Road',
        location: 'Near Clock Tower',
        startTime: now.add(const Duration(minutes: 35)),
        maxParticipants: 4,
        creatorId: 'student_neha',
        participantIds: const ['student_neha', 'student_riya', 'student_tara'],
      ),
      Hangout(
        id: 'sample_cards_55m',
        title: 'Playing Cards (Uno & Bluff)',
        location: 'Hostel A Common Room',
        startTime: now.add(const Duration(minutes: 55)),
        maxParticipants: 6,
        creatorId: 'student_kabir',
        participantIds: const [
          'student_kabir',
          'student_arjun',
          'student_dev',
          'student_zoya',
          'student_isha',
          'student_vikram',
        ],
      ),
      Hangout(
        id: 'sample_hostel_a_80m',
        title: 'Hostel A Meetup',
        location: 'Hostel A Lawn',
        startTime: now.add(const Duration(hours: 1, minutes: 20)),
        maxParticipants: 8,
        creatorId: 'student_aman',
        participantIds: const [
          'student_aman',
          'student_priya',
          'student_kunal',
        ],
      ),
      Hangout(
        id: 'sample_study_130m',
        title: 'Exam Notes & Study',
        location: 'Central Library 2nd Floor',
        startTime: now.add(const Duration(hours: 2, minutes: 10)),
        maxParticipants: 5,
        creatorId: 'student_siddharth',
        participantIds: const [
          'student_siddharth',
          'student_ananya',
          'student_divya',
        ],
      ),
      Hangout(
        id: 'sample_cricket_210m',
        title: 'Gully Cricket Match',
        location: 'Backyard Ground',
        startTime: now.add(const Duration(hours: 3, minutes: 30)),
        maxParticipants: 10,
        creatorId: 'student_rahul',
        participantIds: const [
          'student_rahul',
          'student_nikhil',
          'student_sneha',
          'student_yash',
        ],
      ),
      Hangout(
        id: 'sample_dinner_285m',
        title: 'Mess Dinner Together',
        location: 'Hostel B Mess',
        startTime: now.add(const Duration(hours: 4, minutes: 45)),
        maxParticipants: 6,
        creatorId: 'student_pooja',
        participantIds: const [
          'student_pooja',
          'student_rohan',
          'student_meera',
          'student_aarav',
        ],
      ),
      Hangout(
        id: 'sample_maggi_450m',
        title: 'Late Night Maggi Run',
        location: 'Night Canteen',
        startTime: now.add(const Duration(hours: 7, minutes: 30)),
        maxParticipants: 6,
        creatorId: 'student_yash',
        participantIds: const ['student_yash', 'student_kabir'],
      ),
    ];
  }
}
