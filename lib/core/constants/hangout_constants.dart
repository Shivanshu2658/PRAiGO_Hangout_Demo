// app wide constants for hangout feed and limits
class HangoutConstants {
  const HangoutConstants._();

  // default 6 hrs window for feed
  static const Duration defaultUpcomingWindow = Duration(hours: 6);

  // options user can pick in filter chips
  static const List<int> availableWindowHours = [3, 6, 12, 24];

  static const int defaultMaxParticipants = 6;

  // cap so nobody enters 9999
  static const int maxAllowedParticipants = 100;
}
