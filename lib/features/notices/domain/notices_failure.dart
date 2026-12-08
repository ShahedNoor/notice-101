/// The only error type the presentation layer sees. Raw network errors
/// never reach the UI.
class NoticesFailure implements Exception {
  const NoticesFailure(this.reason);

  final NoticesFailureReason reason;

  @override
  String toString() => 'NoticesFailure($reason)';
}

enum NoticesFailureReason { offline, server, unknown }
