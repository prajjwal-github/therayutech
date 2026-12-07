import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/responsive.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/auth/auth_apis.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/mobile_input_field.dart';
import 'package:therayu_doctor/utils/colors.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthApis _authApis = AuthApis();
  bool _isLoading = false;

  // Mobile <-> email swap: the mobile path collects an email alongside the
  // phone number (below); the email path is the mirror image — no Google/
  // OAuth involved, just a typed email verified by a code we send there,
  // collecting a mobile number alongside it instead. Every account ends up
  // with both on file regardless of which one it registered through.
  // Email is the default here (SMS credits are limited); mobile is still one
  // tap away via the toggle below.
  bool _emailMode = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _useEmailInstead() {
    setState(() => _emailMode = true);
  }

  void _useMobileInstead() {
    setState(() => _emailMode = false);
  }

  void _handleGetEmailOTP() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      await _authApis.requestEmailOTP(
        email: _emailController.text.trim(),
        purpose: 'SIGNUP',
        context: context,
        redirectTo: () => Navigator.pushNamed(
          context,
          'verify_email_otp',
          arguments: {
            'purpose': 'SIGNUP',
            'email': _emailController.text.trim(),
            'mobile': _phoneController.text.trim(),
          },
        ),
      );
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleGetOTP() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      await _authApis.requestOTP(
        mobile: _phoneController.text,
        purpose: 'SIGNUP',
        context: context,
        redirectTo: () => Navigator.pushNamed(
          context,
          'verify_otp',
          arguments: {
            'purpose': 'SIGNUP',
            'mobile': _phoneController.text,
            // The mobile/OTP path needs the email carried through to the
            // verify screen so it can reach signUp() once the OTP checks
            // out — email is required at signup either way now.
            'email': _emailController.text.trim(),
          },
        ),
      );
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The gradient is painted behind the scroll view so it always covers the
      // viewport, and the page scrolls as soon as the form needs more room than
      // the viewport has -- which is every mobile browser, once the URL bar is
      // showing. The old `Container(height: size.height)` pinned the content to
      // exactly one viewport, so anything past the fold was both clipped and
      // unreachable.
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
                    // The white sheet stretches to whatever height the form
                    // needs instead of being a fixed 393x599 asset that gets
                    // clipped the moment the viewport is shorter.
                    Positioned.fill(
                      child: SvgPicture.asset(
                        'assets/icons/login_vector.svg',
                        fit: BoxFit.fill,
                      ),
                    ),
                    Form(
                      key: _formKey,
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: 10,
                          right: 10,
                          top: context.spacing(100, shortFactor: 0.5),
                          bottom: 24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'Welcome to Therayu',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 24,
                                height: 21 / 24,
                                letterSpacing: -0.32,
                                fontWeight: FontWeight.w600,
                                color: Color(primaryColor),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Your care, your schedule',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                height: 23 / 16,
                                letterSpacing: -0.32,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF939393),
                              ),
                            ),
                            SizedBox(height: context.spacing(40)),
                            if (_emailMode) ...[
                              const Text(
                                'Enter your email to continue',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  height: 23 / 16,
                                  letterSpacing: -0.32,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF939393),
                                ),
                              ),
                              const SizedBox(height: 15),
                              _buildEmailField(editable: true),
                              const SizedBox(height: 15),
                              const Text(
                                'Mobile number',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: Color(0xFF939393),
                                ),
                              ),
                              const SizedBox(height: 8),
                              MobileInputField(phoneController: _phoneController),
                              const SizedBox(height: 30),
                              SizedBox(
                                width: double.infinity,
                                height: 58,
                                child: CustomButton(
                                  text: _isLoading ? 'Sending...' : 'Get OTP',
                                  onPressed: _isLoading ? null : _handleGetEmailOTP,
                                  width: double.infinity,
                                  fontSize: 18,
                                ),
                              ),
                            ] else ...[
                              const Text(
                                'Enter your phone number to continue as a doctor',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  height: 23 / 16,
                                  letterSpacing: -0.32,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF939393),
                                ),
                              ),
                              const SizedBox(height: 15),
                              MobileInputField(phoneController: _phoneController),
                              const SizedBox(height: 15),
                              _buildEmailField(editable: false),
                              const SizedBox(height: 30),
                              SizedBox(
                                width: double.infinity,
                                height: 58,
                                child: CustomButton(
                                  text: _isLoading ? 'Sending...' : 'Get OTP',
                                  onPressed: _isLoading ? null : _handleGetOTP,
                                  width: double.infinity,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            const Text(
                              'or',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Color(0xFF939393),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              spacing: 20,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // No Google/OAuth involved — just swaps to
                                // whichever field isn't showing yet.
                                InkWell(
                                  onTap: _emailMode ? _useMobileInstead : _useEmailInstead,
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: const Color(0xFF939393)),
                                    ),
                                    child: Icon(
                                      _emailMode ? Icons.phone_android_outlined : Icons.email_outlined,
                                      color: const Color(secondaryColor),
                                      size: 20,
                                    ),
                                  ),
                                ),
                                // Apple sign-in stays disabled — greyed out, not tappable.
                                Opacity(
                                  opacity: 0.35,
                                  child: Image.asset(
                                    'assets/images/apple_logo.png',
                                    height: 40,
                                    width: 40,
                                    color: Colors.grey,
                                    colorBlendMode: BlendMode.saturation,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Already have an account?',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    color: Color(0xFF939393),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: () =>
                                      Navigator.pushNamed(context, 'login'),
                                  child: const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: Color(secondaryColor),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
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
      ),
    );
  }

  /// [editable]=false is the always-required email field on the mobile
  /// signup path; [editable]=true is the email-path's own typed field, with
  /// a close icon to switch back to mobile instead.
  Widget _buildEmailField({required bool editable}) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF939393)),
      ),
      child: Row(
        children: [
          Icon(Icons.email_outlined,
              color: editable ? const Color(secondaryColor) : const Color(0xFF939393), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              // Required either way — every account gets an email on file
              // regardless of which method it signs up through.
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) return 'Email is required';
                if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                letterSpacing: -0.32,
                fontWeight: FontWeight.w400,
                color: Color(primaryColor),
              ),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 16),
                hintText: 'Email address',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  letterSpacing: -0.32,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF939393),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
            ),
          ),
          if (editable)
            // The "vice versa" half of the toggle — back to mobile+email.
            GestureDetector(
              onTap: _useMobileInstead,
              child: const Icon(Icons.close, color: Color(0xFF939393), size: 20),
            ),
        ],
      ),
    );
  }
}
