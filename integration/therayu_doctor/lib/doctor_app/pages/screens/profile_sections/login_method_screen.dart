import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/auth/auth_apis.dart';
import 'package:therayu_doctor/services/msg91_otp_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Lets a signed-in doctor switch which OTP channel (mobile or email) they
/// sign in with. Only the currently-selected method works at login — this
/// screen is the one place that selection can be changed, and doing so
/// requires proving ownership of the target channel with a fresh OTP.
class LoginMethodScreen extends StatefulWidget {
  const LoginMethodScreen({super.key});

  @override
  State<LoginMethodScreen> createState() => _LoginMethodScreenState();
}

class _LoginMethodScreenState extends State<LoginMethodScreen> {
  final AuthApis _authApis = AuthApis();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());

  bool _loading = true;
  String? _phone;
  String? _email;
  String _currentMethod = 'MOBILE';

  // The method an OTP has been sent for and is awaiting confirmation.
  String? _pendingMethod;
  bool _sendingOtp = false;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _otpControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final me = await _authApis.fetchMe(context: context);
    if (!mounted) return;
    setState(() {
      _phone = me?['phone'];
      _email = me?['email'];
      _currentMethod = (me?['loginMethod'] ?? 'MOBILE').toUpperCase();
      _loading = false;
    });
  }

  Future<void> _startSwitch(String targetMethod) async {
    if (targetMethod == _currentMethod || _sendingOtp || _pendingMethod != null) return;
    if (targetMethod == 'EMAIL' && (_email == null || _email!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add an email address in Edit Profile first')),
      );
      return;
    }

    setState(() => _sendingOtp = true);
    if (targetMethod == 'EMAIL') {
      await _authApis.requestEmailOTP(
        email: _email!,
        // Not SIGNIN - the account's current login method is deliberately
        // the *other* channel here, so a SIGNIN-purpose request would be
        // rejected before it ever reaches this switch flow.
        purpose: 'SWITCH',
        context: context,
        redirectTo: () async {
          if (mounted) setState(() => _pendingMethod = 'EMAIL');
          return null;
        },
      );
    } else {
      await _authApis.requestOTP(
        mobile: _phone!,
        purpose: 'SWITCH',
        context: context,
        redirectTo: () async {
          if (mounted) setState(() => _pendingMethod = 'MOBILE');
          return null;
        },
      );
    }
    if (mounted) setState(() => _sendingOtp = false);
  }

  Future<void> _confirm() async {
    final otp = _otpControllers.map((c) => c.text).join();
    final pending = _pendingMethod;
    if (otp.length < 6 || pending == null) return;

    setState(() => _verifying = true);

    // Mobile OTPs go through the MSG91 widget: the digits are exchanged for
    // MSG91's signed token, which is what the backend actually verifies —
    // exactly like the sign-in/sign-up screens. Email OTPs are our own and
    // travel as the raw digits.
    String credential = otp;
    if (pending == 'MOBILE') {
      final verified = await Msg91OtpService.verify(otp);
      if (!verified.ok) {
        if (mounted) {
          setState(() => _verifying = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(verified.error!)));
        }
        return;
      }
      credential = verified.token ?? otp;
    }

    if (!mounted) return;
    final ok = await _authApis.changeLoginMethod(
      targetMethod: pending,
      otp: credential,
      context: context,
    );
    if (!mounted) return;
    if (ok) {
      setState(() {
        _currentMethod = pending;
        _pendingMethod = null;
        _verifying = false;
        for (final c in _otpControllers) {
          c.clear();
        }
      });
    } else {
      setState(() => _verifying = false);
    }
  }

  void _cancelPending() {
    setState(() {
      _pendingMethod = null;
      for (final c in _otpControllers) {
        c.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text(
          'Login Method',
          style: TextStyle(
            color: Color(primaryColor),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(secondaryColor)))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Choose which one you use to sign in. Only your selected '
                  'method works at login — the other stays on file but '
                  "won't sign you in until you switch back.",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: Color(0xFF939393),
                  ),
                ),
                const SizedBox(height: 20),
                _methodTile(
                  method: 'MOBILE',
                  title: 'Mobile OTP',
                  subtitle: (_phone == null || _phone!.isEmpty) ? 'Not on file' : _phone!,
                  icon: Icons.phone_android_outlined,
                  enabled: _phone != null && _phone!.isNotEmpty,
                ),
                const SizedBox(height: 12),
                _methodTile(
                  method: 'EMAIL',
                  title: 'Email OTP',
                  subtitle: (_email == null || _email!.isEmpty)
                      ? 'Add an email in Edit Profile first'
                      : _email!,
                  icon: Icons.email_outlined,
                  enabled: _email != null && _email!.isNotEmpty,
                ),
                if (_pendingMethod != null) ...[
                  const SizedBox(height: 28),
                  Text(
                    'Enter the code sent to your ${_pendingMethod == 'EMAIL' ? 'email' : 'mobile'}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (i) {
                      return Container(
                        width: 42,
                        height: 50,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFF939393)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: _otpControllers[i],
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                            color: Color(primaryColor),
                          ),
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                          ),
                          onChanged: (v) {
                            if (v.length == 1 && i < 5) {
                              FocusScope.of(context).nextFocus();
                            } else if (v.isEmpty && i > 0) {
                              FocusScope.of(context).previousFocus();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _verifying ? null : _cancelPending,
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _verifying ? null : _confirm,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(secondaryColor),
                          ),
                          child: _verifying
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Confirm'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }

  Widget _methodTile({
    required String method,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool enabled,
  }) {
    final isCurrent = _currentMethod == method;
    final tappable = enabled && !isCurrent && !_sendingOtp && _pendingMethod == null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        onTap: tappable ? () => _startSwitch(method) : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isCurrent ? const Color(secondaryColor) : const Color(0xFF939393),
            ),
            borderRadius: BorderRadius.circular(12),
            color: isCurrent
                ? const Color(secondaryColor).withValues(alpha: 0.06)
                : Colors.white,
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(secondaryColor)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xFF939393),
                      ),
                    ),
                  ],
                ),
              ),
              if (isCurrent)
                const Icon(Icons.check_circle, color: Color(secondaryColor))
              else if (enabled)
                const Icon(Icons.chevron_right, color: Color(0xFF939393)),
            ],
          ),
        ),
      ),
    );
  }
}
