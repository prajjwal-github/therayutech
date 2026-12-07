import 'package:flutter/material.dart';

/// App-wide route observer.
///
/// Lets a screen react to being covered by a pushed route. Used by the live
/// consultation (CR4) so an ongoing call can raise a persistent floating
/// banner when the doctor opens the assessment on top of it.
final RouteObserver<ModalRoute<void>> appRouteObserver =
    RouteObserver<ModalRoute<void>>();
