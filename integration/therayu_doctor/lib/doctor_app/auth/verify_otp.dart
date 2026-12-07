import 'dart:async';
import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/responsive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/auth/auth_apis.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/services/msg91_otp_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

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

  void _handleVerifyOTP(Map<String, dynamic>? args) async {
    final otp = otpControllers.map((c) => c.text).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid OTP')),
      );
      return;
    }

    setState(() => _isVerifying = true);

    if (args?['purpose'] == 'SIGNIN') {
      await AuthApis().signIn(
        mobile: args!['mobile'],
        otp: otp,
        redirectTo: () => Navigator.pushNamedAndRemoveUntil(
          context,
          '/',
          (Route<dynamic> route) => false,
        ),
        context: context,
      );
    } else {
      final role = await const FlutterSecureStorage().read(key: 'role');
      if (!mounted) return;
      if (role == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Role not set. Please restart the app.')),
        );
      } else if (args?['mobile'] != null && args!['mobile'].toString().isNotEmpty) {
        await AuthApis().signUp(
          mobile: args['mobile'],
          email: '',
          otp: otp,
          redirectTo: () => Navigator.pushNamedAndRemoveUntil(
            context,
            '/',
            (Route<dynamic> route) => false,
          ),
          context: context,
        );
      }
    }

    if (mounted) setState(() => _isVerifying = false);
  }

  void _handleResendOTP(Map<String, dynamic>? args) async {
    setState(() => _isResending = true);
    await AuthApis().requestOTP(
      mobile: args!['mobile'],
      purpose: args['purpose'],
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
    return Scaffold(
      // The gradient is painted behind the scroll view so it always covers the
      // viewport, and the page scrolls as soon as the content needs more room
      // than the viewport has -- which is every mobile browser, once the URL
      // bar is showing.
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(primaryColor), Color(0xFF256D7C)],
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
                    // The white sheet stretches to whatever height the content
                    // needs instead of being a fixed 393x599 asset that gets
                    // clipped the moment the viewport is shorter.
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
                            'Verify OTP',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 24,
                              height: 21 / 24,
                              letterSpacing: -0.32,
                              color: Color(primaryColor),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "We've sent a 6-digit code to +91 XXXXX ${args?['mobile']?.toString().substring(5, 10) ?? '67890'}",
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
                          GestureDetector(
                            onTap: () => Navigator.pushReplacementNamed(
                              context,
                              args?['purpose'] == 'SIGNIN' ? 'login' : 'signup',
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                'Change number',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                  height: 1.3125,
                                  letterSpacing: -0.32,
                                  color: Color(secondaryColor),
                                  decoration: TextDecoration.underline,
                                  decorationColor: Color(secondaryColor),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                  //input boxes for OTP
                  // Flexible + a capped width: the six boxes sit at their
                  // designed 48 px when there is room and shrink together on a
                  // narrow phone, instead of overflowing the row.
                  Row(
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
                              // Normalise native numerals to ASCII 0-9.
                              AsciiDigitsFormatter(),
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
                  const SizedBox(height: 16),
                  //verify button
                  SizedBox(
                    width: 282,
                    height: 58,
                    child: CustomButton(
                      text: _isVerifying ? "Verifying..." : "Verify",
                      onPressed: () async {
                        String otp = "";
                        for (var otpController in otpControllers) {
                          otp += otpController.text;
                        }
                        if (otp.length < 6) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Please enter valid OTP")),
                          );
                          return;
                        }
                        debugPrint(
                          "From verify otp page : phone number ${args?["mobile"]} and purpose ${args?["purpose"]}",
                        );
                        // With the MSG91 widget on, the backend expects its
                        // signed access token rather than the digits; with it
                        // off this hands the digits back unchanged.
                        final verified = await Msg91OtpService.verify(otp);
                        if (!context.mounted) return;
                        if (!verified.ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(verified.error!)),
                          );
                          return;
                        }
                        final credential = verified.token ?? otp;
                        // SignIn
                        if (args?["purpose"] == "SIGNIN") {
                          debugPrint(
                            "Calling sign in api using mobile : ${args?["mobile"]} and otp : $otp",
                          );
                          setState(() => _isVerifying = !_isVerifying);
                          await AuthApis().signIn(
                            mobile: args?["mobile"],
                            otp: credential,
                            redirectTo: () => Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/',
                              (Route<dynamic> route) => false,
                            ),
                            context: context,
                          );
                          if (mounted) setState(() => _isVerifying = !_isVerifying);
                        }
                        // SignUp
                        else {
                          String? role = await FlutterSecureStorage().read(
                            key: "role",
                          );
                          if (!mounted) return;
                          if (args?["mobile"] != null &&
                              (args?["mobile"].toString().isNotEmpty ??
                                  false) &&
                              role != null) {
                            setState(() => _isVerifying = !_isVerifying);
                            await AuthApis().signUp(
                              mobile: args!["mobile"],
                              email: (args["email"] as String?) ?? "",
                              otp: credential,
                              redirectTo: () =>
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    role == "INSTRUCTOR"
                                        ? 'update_yoga_profile'
                                        : 'update_doctor_profile',
                                    (Route<dynamic> route) => false,
                                  ),
                              context: context,
                            );
                            if (mounted) {
                              setState(() => _isVerifying = !_isVerifying);
                            }
                          }
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),
                  Container(
                    width: 213,
                    height: 44,
                    margin: const EdgeInsets.symmetric(horizontal: 90),
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                    alignment: Alignment.center,
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          height: 1.3125,
                          letterSpacing: -0.32,
                          color: Color(0xFF939393),
                        ),
                        children: [
                          const TextSpan(text: 'Resend OTP in '),
                          TextSpan(
                            text: '$secondsRemaining',
                            style: const TextStyle(color: Color(0xFF0A3547)),
                          ),
                        ],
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

/// Converts native numerals (Devanagari ०-९, Arabic-Indic ٠-٩ / ۰-۹) typed by
/// localized keyboards into ASCII 0-9 and drops anything else — so the OTP
/// renders correctly and is always sent to the server as plain digits.
class AsciiDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final out = StringBuffer();
    for (final r in newValue.text.runes) {
      if (r >= 0x30 && r <= 0x39) {
        out.writeCharCode(r); // ASCII 0-9
      } else if (r >= 0x0966 && r <= 0x096F) {
        out.write(r - 0x0966); // Devanagari
      } else if (r >= 0x0660 && r <= 0x0669) {
        out.write(r - 0x0660); // Arabic-Indic
      } else if (r >= 0x06F0 && r <= 0x06F9) {
        out.write(r - 0x06F0); // Extended Arabic-Indic
      }
    }
    final text = out.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
