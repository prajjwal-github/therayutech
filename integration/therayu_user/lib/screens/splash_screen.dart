import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/auth/auth_apis.dart';
import 'package:therayu_user/services/call_notification_service.dart'
    if (dart.library.html) 'package:therayu_user/services/call_notification_service_stub.dart';
import 'package:therayu_user/services/user_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/icons.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _vectorController;
  late AnimationController _logoController;
  bool _checking = false;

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
    _vectorController.forward();

    // Start logo animation while vectors are moving
    await Future.delayed(const Duration(milliseconds: 100));
    _logoController.forward();

    // Navigate after total 2 seconds
    await Future.delayed(const Duration(milliseconds: 2000));

    if (mounted) setState(() => _checking = true);
    redirectLogic();
  }

  void redirectLogic() async {
    FlutterSecureStorage storage = FlutterSecureStorage();
    String? tokenExpiry = await storage.read(key: 'expiresIn');
    debugPrint("token expiry present: ${tokenExpiry != null}");

    // Show onboarding only on a fresh install / first-ever launch — not on
    // every day's first open. The flag persists across restarts and is only
    // gone again after an uninstall/reinstall, so a returning user (signed in
    // or not) never sees it again. Onboarding itself routes on to home or
    // login depending on whether the user is signed in.
    final hasSeenOnboarding = await storage.read(key: 'hasSeenOnboarding');
    if (hasSeenOnboarding == null) {
      await storage.write(key: 'hasSeenOnboarding', value: 'true');
      if (mounted) {
        Navigator.pushReplacementNamed(context, 'onboarding');
      }
      return;
    }

    if (tokenExpiry == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, 'login');
      }
      return;
    }

    // token is available and is valid
    if (await UserService().isTokenValid()) {
      debugPrint("token is valid");

      // Always re-fetch userId from the server to prevent stale/cross-user data.
      // A stale cached userId (e.g. from a previous user on the same device) would
      // cause all API calls to return the wrong user's data.
      debugPrint("refreshing user id from server");
      int userIdResponse = await AuthApis().requestUserId(
        accessToken: await storage.read(key: "accessToken") ?? "",
      );

      if (userIdResponse == 200) {
        // Redirect to home page
        CallNotificationService.start();
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            'home',
            (Route<dynamic> route) => false,
          );
          return;
        }
      }
      // user is signed up but not created profile yet
      else if (userIdResponse == 404 || userIdResponse == 400) {
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            'create_user',
            (Route<dynamic> route) => false,
          );
        }
        return;
      }
      // network error — fall back to cached userId if available
      else {
        final cachedUserId = await storage.read(key: "userId");
        if (cachedUserId != null) {
          debugPrint("network error, using cached userId: $cachedUserId");
          CallNotificationService.start();
          if (mounted) Navigator.pushReplacementNamed(context, 'home');
        } else {
          if (mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              'login',
              (Route<dynamic> route) => false,
            );
          }
        }
        return;
      }
    }

    String? refreshToken = await storage.read(key: "refreshToken");

    // get new access token from refresh token and check redirectLogic again
    if (refreshToken != null) {
      if (!mounted) return;
      if (await AuthApis().getNewAccessToken(context: context) == 200) {
        redirectLogic();
        return;
      }
    }
    if (mounted) {
      Navigator.pushReplacementNamed(context, 'login');
      return;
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

            // Show subtle loading indicator while redirect logic runs
            if (_checking)
              const Positioned(
                bottom: 48,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white54),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
