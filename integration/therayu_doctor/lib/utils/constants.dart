final adminServerIP = 'https://api.admin.therayu.com';
final doctorServerIP = 'https://api.doctor.therayu.com';
final userServerIP = 'https://api.user.therayu.com';

class AppConstant {
  static const String baseAiUrl = 'http://72.61.172.11:8000';

  /// AI pose server used during video calls. The patient's app connects to it;
  /// the doctor's app gets results over the call's data channel and does not
  /// connect itself. Kept here so both apps document the same address.
  static const String aiWsUrl = String.fromEnvironment(
    'AI_WS_URL',
    defaultValue: 'wss://ai.therayu.com/ws',
  );
  static const String baseWebUrl = 'http://72.61.172.11:5173';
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
  static const String storageHost = '72.61.172.11';
}
