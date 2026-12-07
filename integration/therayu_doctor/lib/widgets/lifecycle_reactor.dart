import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/token_manager.dart';

/// App-root lifecycle observer. On resume it proactively refreshes a stale
/// access token, so the first request after a long background doesn't fail
/// with a 401 and bounce the user to login.
class LifecycleReactor extends StatefulWidget {
  final Widget child;
  const LifecycleReactor({super.key, required this.child});

  @override
  State<LifecycleReactor> createState() => _LifecycleReactorState();
}

class _LifecycleReactorState extends State<LifecycleReactor>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Fire-and-forget; failures are reported inside TokenManager.
      TokenManager.instance.refreshIfNeeded();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
