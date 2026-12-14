enum HangoutErrorCode {
  notFound,
  hangoutFull,
  alreadyJoined,
  notJoined,
  invalidInput,
  persistenceFailure,
}

// custom exception for hangout errors so we can show nice message in UI
class HangoutException implements Exception {
  const HangoutException(this.code, this.message);

  final HangoutErrorCode code;
  final String message;

  @override
  String toString() => 'HangoutException($code): $message';
}
