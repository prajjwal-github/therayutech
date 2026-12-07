import 'dart:async';
import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/responsive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/auth/auth_apis.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Verifies the emailed OTP — the email-sign-in equivalent of
/// VerifyOtpScreen. Kept as its own screen rather than folded into the
/// mobile one: there's no MSG91 widget token exchange here, no country code,
/// and the "sent to" copy needs to show an email address instead of a masked
/// phone number, so sharing the mobile screen would mean branching almost
/// every line of it.
class VerifyEmailOtpScreen extends StatefulWidget {
  const VerifyEmailOtpScreen({super.key});

  @override
  State<VerifyEmailOtpScreen> createState() => _VerifyEmailOtpScreenState();
}

class _VerifyEmailOtpScreenState extends State<VerifyEmailOtpScreen> {
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final AuthApis _authApis = AuthApis();

  int secondsRemaining = 59;
  Timer? _timer;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => secondsRemaining = 59);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        timer.cancel();
      } else {
        if (mounted) setState(() => secondsRemaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in otpControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _handleVerifyOTP(Map<String, dynamic>? args) async {
    final otp = otpControllers.map((c) => c.text).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid code')),
      );
      return;
    }

    final email = args?['email'] as String?;
    final purpose = args?['purpose'] as String?;
    if (email == null || email.isEmpty || purpose == null) return;

    setState(() => _isVerifying = true);

    if (purpose == 'SIGNIN') {
      await _authApis.signInWithEmail(
        email: email,
        otp: otp,
        context: context,
        redirectTo: () => Navigator.pushNamedAndRemoveUntil(
          context,
          '/',
          (Route<dynamic> route) => false,
        ),
      );
    } else {
      final mobile = args?['mobile'] as String?;
      String? role = await const FlutterSecureStorage().read(key: 'role');
      if (!mounted) return;
      await _authApis.signUpWithEmail(
        email: email,
        otp: otp,
        mobile: mobile ?? '',
        context: context,
        redirectTo: () => Navigator.pushNamedAndRemoveUntil(
          context,
          role == 'INSTRUCTOR' ? 'update_yoga_profile' : 'update_doctor_profile',
          (Route<dynamic> route) => false,
        ),
      );
    }

    if (mounted) setState(() => _isVerifying = false);
  }

  Future<void> _handleResendOTP(Map<String, dynamic>? args) async {
    final email = args?['email'] as String?;
    final purpose = args?['purpose'] as String?;
    if (email == null || purpose == null) return;

    setState(() => _isResending = true);
    await _authApis.requestEmailOTP(
      email: email,
      purpose: purpose,
      context: context,
      redirectTo: () {
        if (mounted) {
          for (final c in otpControllers) {
            c.clear();
          }
          _startTimer();
        }
        return Future.value();
      },
    );
    if (mounted) setState(() => _isResending = false);
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final email = args?['email'] as String? ?? '';
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A3547), Color(0xFF256D7C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ViewportScrollView(
          intrinsic: true,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: context.spacing(90)),
                child: const Image(
                  image: AssetImage('assets/images/therayu_logo.png'),
                ),
              ),
              SizedBox(height: context.spacing(50)),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: SvgPicture.asset(
                        'assets/icons/login_vector.svg',
                        fit: BoxFit.fill,
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.only(
                        top: context.spacing(100, shortFactor: 0.5),
                        bottom: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Verify Your Email',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 24,
                              height: 21 / 24,
                              letterSpacing: -0.32,
                              color: Color(0xFF0A3547),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              "We've sent a 6-digit code to $email",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                                height: 21 / 16,
                                letterSpacing: -0.32,
                                color: Color(0xFF939393),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(6, (index) {
                                return Flexible(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    constraints: const BoxConstraints(maxWidth: 48),
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFF939393),
                                        width: 1,
                                      ),
                                    ),
                                    child: TextField(
                                      controller: otpControllers[index],
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      maxLength: 1,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 22,
                                        color: Color(0xFF0A3547),
                                      ),
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        filled: false,
                                        contentPadding: EdgeInsets.zero,
                                        isDense: false,
                                      ),
                                      onChanged: (value) {
                                        if (value.length == 1 &&
                                            index < otpControllers.length - 1) {
                                          FocusScope.of(context).nextFocus();
                                        } else if (value.isEmpty && index > 0) {
                                          FocusScope.of(context).previousFocus();
                                        }
                                      },
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: 282,
                            height: 58,
                            child: CustomButton(
                              text: _isVerifying ? 'Verifying...' : 'Verify',
                              onPressed: _isVerifying ? null : () => _handleVerifyOTP(args),
                            ),
                          ),
                          const SizedBox(height: 30),
                          secondsRemaining > 0
                              ? Text(
                                  'Resend code in ${secondsRemaining}s',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 16,
                                    height: 1.3125,
                                    letterSpacing: -0.32,
                                    color: Color(0xFF939393),
                                  ),
                                )
                              : TextButton(
                                  onPressed: _isResending ? null : () => _handleResendOTP(args),
                                  child: Text(
                                    _isResending ? 'Sending...' : 'Resend code',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                      color: Color(primaryColor),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
