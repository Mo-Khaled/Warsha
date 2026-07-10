import 'package:flutter/widgets.dart';

/// Shared route observer so screens can reload their data via [RouteAware]
/// when they become visible again after a pushed screen is popped (e.g. the
/// workshop owner dashboard refreshing after returning from a sub-screen).
final RouteObserver<PageRoute<dynamic>> appRouteObserver =
    RouteObserver<PageRoute<dynamic>>();
