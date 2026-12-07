import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/responsive.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/auth/auth_apis.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/mobile_input_field.dart';
import 'package:therayu_doctor/services/biometric_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  static const _storage = FlutterSecureStorage();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthApis _authApis = AuthApis();
  bool _isLoading = false;
  bool _biometricAvailable = false;
  bool _hasSession = false;

  // Mobile <-> email swap: exactly one of these two is ever shown.
  bool _emailMode = false;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometric() async {
    final available = await BiometricService.isAvailable();
    final expiry = await _storage.read(key: 'expiresIn');
    final hasSession = expiry != null &&
        (DateTime.tryParse(expiry)?.isAfter(DateTime.now()) ?? false);
    if (mounted) {
      setState(() { _biometricAvailable = available; _hasSession = hasSession; });
    }
  }

  Future<void> _signInWithBiometric() async {
    final ok = await BiometricService.authenticate();
    if (!ok || !mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, 'home', (r) => false);
  }

  /// Switches the mobile field for a typed email field — the "vice versa"
  /// toggle back is [_useMobileInstead].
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
        purpose: 'SIGNIN',
        context: context,
        redirectTo: () => Navigator.pushNamed(
          context,
          'verify_email_otp',
          arguments: {
            'purpose': 'SIGNIN',
            'email': _emailController.text.trim(),
          },
        ),
      );
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleGetOTP() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      await AuthApis().requestOTP(
        mobile: _phoneController.text,
        purpose: "SIGNIN",
        context: context,
        redirectTo: () => Navigator.pushNamed(
          context,
          'verify_otp',
          arguments: {
            'purpose': "SIGNIN",
            'mobile': _phoneController.text,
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
                              'Welcome Back to Therayu',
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
                            Text(
                              _emailMode
                                  ? 'Enter your email to continue'
                                  : 'Enter your phone number to continue as a doctor',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                height: 23 / 16,
                                letterSpacing: -0.32,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF939393),
                              ),
                            ),
                            const SizedBox(height: 15),
                            // Mobile <-> email swap: exactly one of these two
                            // is ever shown, never both.
                            _emailMode
                                ? _buildEmailField()
                                : MobileInputField(phoneController: _phoneController),
                            SizedBox(height: context.spacing(80, shortFactor: 0.35)),
                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: CustomButton(
                                text: _isLoading ? 'Sending...' : 'Get OTP',
                                onPressed: _isLoading
                                    ? null
                                    : (_emailMode ? _handleGetEmailOTP : _handleGetOTP),
                                width: double.infinity,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'or',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Color(0xFF939393),
                                fontSize: 16,
                              ),
                            ),
                            if (_biometricAvailable && _hasSession) ...[
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: _signInWithBiometric,
                                child: Container(
                                  width: double.infinity,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: const Color(secondaryColor),
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.fingerprint_rounded,
                                          color: Color(secondaryColor), size: 26),
                                      SizedBox(width: 10),
                                      Text(
                                        'Sign in with Biometrics',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Color(secondaryColor),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'or',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: Color(0xFF939393),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              spacing: 20,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // No Google/OAuth involved — just switches to
                                // the email field above.
                                InkWell(
                                  onTap: _useEmailInstead,
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: const Color(0xFF939393)),
                                    ),
                                    child: const Icon(Icons.email_outlined,
                                        color: Color(secondaryColor), size: 20),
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
                                  "Don't have an account?",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    color: Color(0xFF939393),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: () =>
                                      Navigator.pushNamed(context, 'signup'),
                                  child: const Text(
                                    'Signup',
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

  Widget _buildEmailField() {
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
          const Icon(Icons.email_outlined, color: Color(secondaryColor), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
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
          // The "vice versa" half of the toggle — back to the mobile field.
          GestureDetector(
            onTap: _useMobileInstead,
            child: const Icon(Icons.close, color: Color(0xFF939393), size: 20),
          ),
        ],
      ),
    );
  }
}
