import 'package:flutter/material.dart';

/// Allows read-only dashboard totals to refresh on native/web back navigation,
/// without changing review mutations or recreating the app router.
final appRouteObserver = RouteObserver<PageRoute<dynamic>>();
