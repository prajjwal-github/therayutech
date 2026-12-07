import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/push_notification_service.dart';

/// Web only: a small card asking the visitor to turn on browser notifications.
/// The permission prompt has to come from a tap (Safari ignores it otherwise),
/// so it can't be requested at startup like on Android. On iPhone Safari,
/// where push only works from a Home Screen install, it shows how instead.
/// Renders just [child] everywhere else.
class WebPushPrompt extends StatefulWidget {
  final Widget child;
  const WebPushPrompt({super.key, required this.child});

  @override
  State<WebPushPrompt> createState() => _WebPushPromptState();
}

class _WebPushPromptState extends State<WebPushPrompt> {
  WebPushStatus _status = WebPushStatus.unavailable;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // Let the first screen settle before asking.
      Future.delayed(const Duration(seconds: 4), _check);
    }
  }

  Future<void> _check() async {
    final status = await PushNotificationService.instance.webPushStatus();
    if (mounted) setState(() => _status = status);
  }

  Future<void> _enable() async {
    setState(() => _busy = true);
    await PushNotificationService.instance.enableWebPush();
    if (!mounted) return;
    _busy = false;
    await _check();
  }

  // "Not now" hides it for this visit only; it comes back on the next load.
  void _dismiss() => setState(() => _status = WebPushStatus.unavailable);

  @override
  Widget build(BuildContext context) {
    final homeScreen = _status == WebPushStatus.needsHomeScreen;
    final show = homeScreen || _status == WebPushStatus.notAsked;
    return Stack(
      children: [
        widget.child,
        if (show)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.notifications_active_outlined,
                              color: Color(0xFF35A5B1)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              homeScreen
                                  ? 'To get notifications on iPhone, tap Share, '
                                      'then "Add to Home Screen", and open '
                                      'Therayu from your Home Screen.'
                                  : 'Get notified about appointments, '
                                      'messages and calls.',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: Color(0xFF0A3547),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: _dismiss,
                            child: Text(homeScreen ? 'OK' : 'Not now'),
                          ),
                          if (!homeScreen)
                            TextButton(
                              onPressed: _busy ? null : _enable,
                              child: const Text('Enable'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
