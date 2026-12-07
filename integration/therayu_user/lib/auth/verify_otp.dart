import 'dart:async';
import 'package:flutter/material.dart';
import 'package:therayu_user/utils/responsive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_user/components/buttons/custom_button.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/auth/auth_apis.dart';
import 'package:therayu_user/services/msg91_otp_service.dart';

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
  final AuthApis _authApis = AuthApis();

  int secondsRemaining = 59;
  Timer? _timer;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        timer.cancel();
      } else {
        if (mounted) {
          setState(() {
            secondsRemaining--;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleVerifyOTP(Map<String, dynamic>? args) async {
    final mobile = args?["mobile"] as String?;
    final purpose = args?["purpose"] as String?;

    if (mobile == null || mobile.isEmpty || purpose == null) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    String otp = otpControllers.map((c) => c.text).join();

    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidOtp)),
      );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    // With the MSG91 widget on, the backend expects its signed access token
    // rather than the digits; with it off this hands back the digits unchanged.
    final verified = await Msg91OtpService.verify(otp);
    if (!verified.ok) {
      if (mounted) {
        setState(() => _isVerifying = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(verified.error!)));
      }
      return;
    }
    final credential = verified.token ?? otp;

    if (!mounted) return;

    if (purpose == "SIGNIN") {
      await _authApis.signIn(
        mobile: mobile,
        otp: credential,
        context: context,
      );
    } else {
      await _authApis.signUp(
        mobile: mobile,
        otp: credential,
        context: context,
        email: (args?["email"] as String?) ?? "",
      );
    }

    if (mounted) {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  void _handleResendOTP(Map<String, dynamic>? args) async {
    final mobile = args?["mobile"] as String?;
    final purpose = args?["purpose"] as String?;
    if (mobile == null || purpose == null) return;

    setState(() {
      _isResending = true;
    });

    await _authApis.requestOTP(
      mobile: mobile,
      purpose: purpose,
      context: context,
      onSuccess: () {
        if (mounted) {
          setState(() {
            secondsRemaining = 59;
            _isResending = false;
          });
          startTimer();
          // Clear OTP fields
          for (var controller in otpControllers) {
            controller.clear();
          }
        }
      },
    );

    if (mounted) {
      setState(() {
        _isResending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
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
            colors: [Color(0xFF0A3547), Color(0xFF256D7C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ViewportScrollView(
          intrinsic: true,
          child: Column(
            children: [
              //header and logo
              Padding(
                padding: EdgeInsets.only(top: context.spacing(90)),
                child: const Image(
                  image: AssetImage("assets/images/therayu_logo.png"),
                ),
              ),
              SizedBox(height: context.spacing(50)),

              //  OTP Input Area -- Expanded so the white sheet always reaches
              //  the bottom of the viewport, and grows past it when the content
              //  needs more room.
              Expanded(
                child: Stack(
                  children: [
                    // The white sheet stretches to whatever height the content
                    // needs instead of being a fixed 393x599 asset that gets
                    // clipped the moment the viewport is shorter.
                    Positioned.fill(
                      child: SvgPicture.asset(
                        "assets/icons/login_vector.svg",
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
                          Text(
                            t.verifyOtpTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 24,
                              height: 21 / 24,
                              letterSpacing: -0.32,
                              color: Color(0xFF0A3547),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            t.otpSentTo((args?["mobile"] as String?)?.substring(5, 10) ?? "67890"),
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
                            onTap: () {
                              Navigator.pushReplacementNamed(
                                context,
                                args?["purpose"] == 'SIGNIN' ? 'login' : 'signup',
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                t.changeNumber,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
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
                          const SizedBox(height: 16),

                          //input boxes for OTP
                          // Flexible + a capped width: the six boxes sit at their
                          // designed 48 px when there is room and shrink together
                          // on a narrow phone, instead of overflowing the fixed
                          // 383-px row this used to be.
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
                                        // Normalise native (Devanagari / Arabic-Indic)
                                        // numerals to ASCII so the OTP both renders
                                        // and is sent as plain 0-9 digits.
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
                                        errorBorder: InputBorder.none,
                                        focusedErrorBorder: InputBorder.none,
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
                          SizedBox(height: context.spacing(100, shortFactor: 0.3)),

                          //verify button
                          SizedBox(
                            width: 282,
                            height: 58,
                            child: _isVerifying
                                ? CustomButton(
                                    text: t.verifying,
                                    onPressed: () {},
                                  )
                                : CustomButton(
                                    text: t.verifyAction,
                                    onPressed: () => _handleVerifyOTP(args),
                                  ),
                          ),

                          const SizedBox(height: 30),
                          secondsRemaining > 0
                              ? Text(
                                  t.resendOtpIn('$secondsRemaining'),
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
                                  onPressed: _isResending
                                      ? () {}
                                      : () => _handleResendOTP(args),
                                  child: Text(
                                    _isResending ? t.sending : t.resendOtp,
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
