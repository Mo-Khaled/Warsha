import 'dart:async';

/// Publishes narrowly-scoped data changes so visible consumers can refresh
/// without reloading unrelated customer data.
enum RefreshDomain {
  vehicles,
  bookings,
  profile,
  support,
  workshop,
  notifications,
}

class DomainRefreshNotifier {
  final StreamController<RefreshDomain> _changes =
      StreamController<RefreshDomain>.broadcast();

  Stream<RefreshDomain> get changes => _changes.stream;

  void notify(RefreshDomain domain) {
    if (!_changes.isClosed) _changes.add(domain);
  }

  Future<void> dispose() => _changes.close();
}
