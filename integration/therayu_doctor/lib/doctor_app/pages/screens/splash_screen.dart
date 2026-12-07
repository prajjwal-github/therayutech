import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/doctor_app/auth/auth_apis.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/demo_data.dart';
import 'package:therayu_doctor/utils/images.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _vectorController;
  late AnimationController _logoController;

  late Animation<Offset> _topVectorAnimation;
  late Animation<Offset> _bottomVectorAnimation;
  late Animation<double> _logoOpacity;
  late Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();

    _vectorController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _logoController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Top vector slides from covering screen to top-right corner
    _topVectorAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.47, -0.47),
    ).animate(CurvedAnimation(parent: _vectorController, curve: Curves.linear));

    // Bottom vector slides from covering screen to bottom-left corner
    _bottomVectorAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.47, 0.47),
    ).animate(CurvedAnimation(parent: _vectorController, curve: Curves.linear));

    // Logo fade in
    _logoOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.linear));

    // Logo scale up
    _logoScale = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.linear));

    _startAnimation();
  }

  void _startAnimation() async {
    // Wait 1 second, then start vector animation
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) _vectorController.forward();

    // Start logo animation while vectors are moving
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) _logoController.forward();

    // Navigate after total 3 seconds
    await Future.delayed(const Duration(milliseconds: 2000));

    redirectLogic();
  }

  void redirectLogic() async {
    FlutterSecureStorage storage = FlutterSecureStorage();

    if (useDemoData) {
      String? doctorId = await storage.read(key: 'doctorId');
      final role = await storage.read(key: 'role') ?? 'DOCTOR';
      if (doctorId == null) {
        await storage.write(key: 'doctorId', value: '1');
        await storage.write(key: 'role', value: role);
        doctorId = '1';
      }
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          role == 'INSTRUCTOR' ? 'yoga_home' : 'home',
        );
      }
      return;
    }

    // Show onboarding only on a fresh install / first-ever launch — not on
    // every day's first open. The flag persists across restarts and is only
    // gone again after an uninstall/reinstall, so a returning doctor (signed
    // in or not) never sees it again. It then routes on to home (if signed
    // in) or role selection.
    final hasSeenOnboarding = await storage.read(key: 'hasSeenOnboarding');
    if (hasSeenOnboarding == null) {
      await storage.write(key: 'hasSeenOnboarding', value: 'true');
      if (mounted) Navigator.pushReplacementNamed(context, 'onboarding');
      return;
    }

    String? tokenExpiry = await storage.read(key: 'expiresIn');
    debugPrint("token expiry : $tokenExpiry");
    // if no token available then go to role selector page
    if (tokenExpiry == null) {
      if (mounted) Navigator.pushReplacementNamed(context, 'role_selector');
    }
    // if token is valid
    else if (await DoctorServices().isTokenValid()) {
      debugPrint("token is valid");
      // doctor id available means doctor had created his profile redirect to home else redirect to create profile page
      if (await storage.read(key: "doctorId") != null) {
        // if doctor
        if (await storage.read(key: "role") == "DOCTOR") {
          if (mounted) Navigator.pushReplacementNamed(context, 'home');
        }
        // if instructor
        else if (await storage.read(key: "role") == "INSTRUCTOR") {
          if (mounted) {
            Navigator.pushReplacementNamed(context, 'yoga_home');
          }
        }
      } else {
        // requsting for doctor id
        debugPrint("requesting for doctor id");
        int userIdResponse;
        try {
          userIdResponse = await AuthApis().requestDoctorId();
        } catch (e) {
          debugPrint("requestDoctorId error in splash: $e");
          userIdResponse = -1;
        }
        debugPrint("response from doctor id : $userIdResponse");
        if (userIdResponse == 200) {
          redirectLogic();
          return; // to prevent further code execution
        }
        // Only a confirmed 404 ("no profile row yet") means this account
        // genuinely needs the registration wizard. A timeout, dropped
        // connection or momentary 5xx (-1, 408, 500...) is transient and
        // must not bounce an already-registered doctor back to "fill
        // registration details" on every flaky network blip — go to home
        // instead, which self-heals a missing cached doctorId on its own.
        if (userIdResponse != 404) {
          final role = await storage.read(key: "role");
          if (mounted) {
            Navigator.pushReplacementNamed(
              context,
              role == "INSTRUCTOR" ? 'yoga_home' : 'home',
            );
          }
          return;
        }
        // if id null and role is doctor
        if (await storage.read(key: "role") == "DOCTOR") {
          if (mounted) {
            Navigator.pushReplacementNamed(context, 'update_doctor_profile');
          }
        }
        // if id is null and role is instructor
        else if (await storage.read(key: "role") == "INSTRUCTOR") {
          if (mounted) {
            Navigator.pushReplacementNamed(context, 'update_yoga_profile');
          }
        }
      }

      //requesting access token
    } else if (await storage.read(key: "refreshToken") != null) {
      if (!mounted) return;
      if (await AuthApis().getNewAccessToken(context: context) == 200) {
        redirectLogic();
      } else {
        if (mounted) Navigator.pushReplacementNamed(context, 'role_selector');
      }
    } else {
      if (mounted) Navigator.pushReplacementNamed(context, 'role_selector');
    }
  }

  @override
  void dispose() {
    _vectorController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.maxFinite,
        height: double.infinity,
        decoration: const BoxDecoration(color: Color(primaryColor)),
        child: Stack(
          children: [
            // Background pattern
            Positioned.fill(
              child: Image.asset(
                SplashImages.splashBgPattern,
                fit: BoxFit.cover,
              ),
            ),

            // Top animated vector - covers top portion initially
            AnimatedBuilder(
              animation: _topVectorAnimation,
              builder: (context, child) {
                final screenSize = MediaQuery.of(context).size;
                final dx = _topVectorAnimation.value.dx * screenSize.width;
                final dy = _topVectorAnimation.value.dy * screenSize.height;
                return Transform.translate(
                  offset: Offset(dx, dy),
                  child: Center(
                    child: SizedBox(
                      width: screenSize.width * 1.0,
                      height: screenSize.height * 0.8,
                      child: Image.asset(
                        SplashImages.splashAnimatedVector,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
            ),

            // Bottom vector - covers bottom portion initially
            AnimatedBuilder(
              animation: _bottomVectorAnimation,
              builder: (context, child) {
                final screenSize = MediaQuery.of(context).size;
                final dx = _bottomVectorAnimation.value.dx * screenSize.width;
                final dy = _bottomVectorAnimation.value.dy * screenSize.height;
                return Transform.translate(
                  offset: Offset(dx, dy),
                  child: Center(
                    child: SizedBox(
                      width: screenSize.width * 1.0,
                      height: screenSize.height * 0.8,
                      child: Image.asset(
                        SplashImages.splashAnimatedVector,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
            ),

            // Logo and name tag - animated
            Center(
              child: AnimatedBuilder(
                animation: _logoController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            SplashImages.splashLogo,
                            fit: BoxFit.contain,
                            height: 100,
                          ),
                          const SizedBox(height: 16),
                          Image.asset(
                            SplashImages.splashNameTag,
                            width: 200,
                            height: 60,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
