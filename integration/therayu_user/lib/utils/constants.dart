import 'package:flutter/material.dart';

import 'colors.dart';

class AppConstant {
  static const String baseAdminUrl = 'https://api.admin.therayu.com';
  static const String baseDoctorUrl = 'https://api.doctor.therayu.com';
  static const String baseUserUrl = 'https://api.user.therayu.com';
  static const String baseLabUrl = 'https://api.lab.therayu.com';
  static const String signalWsUrl = 'wss://api.doctor.therayu.com/ws/signal';

  /// AI pose server used during video calls (therayutech upper_body_ai).
  /// Must be wss:// in production: browsers block ws:// from an https page.
  static const String aiWsUrl = String.fromEnvironment(
    'AI_WS_URL',
    defaultValue: 'wss://ai.therayu.com/ws',
  );
  static const String storageBaseUrl = 'http://72.61.172.11:9000';
  static const String turnServerUrl = 'turn:72.61.172.11:3478';
  static const String turnUsername = 'therayu';
  static const String turnCredential = 'therayu2024';
  // --- OTP (MSG91 widget) ---
  // Flip to true ONLY together with OTP_PROVIDER=msg91-widget on the backend:
  // with the flag on the app posts MSG91's access token, with it off it posts
  // the six typed digits, and the backend only accepts one of the two.
  static const bool useMsg91Widget = true;
  static const String msg91WidgetId = '36686f6c7452343439393738';
  static const String msg91TokenAuth = '560920TzaMb6dx46a805a46P1';
  static const String msg91CountryCode = '91';
  // Razorpay — swap rzp_test_ prefix for rzp_live_ before production release
  // static const String razorpayKey = 'rzp_test_RzquguNmt2Rnbv';
    static const String razorpayKey = 'rzp_live_TgaEktA2y1zKQr';

  static ThemeData themeData = ThemeData.light().copyWith(
    // Brand colour scheme — gives every Material widget a consistent base.
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(secondaryColor),
      primary: const Color(secondaryColor),
      secondary: const Color(primaryColor),
    ),
    // Consistent primary buttons app-wide (screens may still override).
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(secondaryColor),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(secondaryColor),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    // Consistent text fields.
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFACACAC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(secondaryColor)),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      indicatorColor: const Color(activeColor),
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: const Color(primaryColor),
      unselectedLabelColor: const Color(0xFF475569),
      labelStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.06,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.06,
      ),
      labelPadding: EdgeInsetsGeometry.zero,
    ),
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: 0,
      backgroundColor: const Color(0xFFFFFFFF),
      iconTheme: const IconThemeData(color: Color(primaryColor)),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
  );
}
