/// The current time, in UTC and to the millisecond: the precision the server and the database
/// keep, so that a time sent and received again compares equal.
DateTime currentTime() {
  return DateTime.fromMillisecondsSinceEpoch(
    DateTime.now().millisecondsSinceEpoch,
    isUtc: true,
  );
}
