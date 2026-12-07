import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:therayu_user/services/push_notification_service.dart';
import 'package:therayu_user/components/connectivity_banner.dart';
import 'package:therayu_user/components/web_push_prompt.dart';
import 'package:therayu_user/utils/firebase_web_config.dart';
import 'package:therayu_user/utils/responsive.dart';
import 'package:therayu_user/utils/error_reporter.dart';
import 'package:therayu_user/widgets/lifecycle_reactor.dart';
import 'package:therayu_user/screens/consent_screen.dart';
import 'package:therayu_user/services/notification_service.dart';
import 'package:therayu_user/services/call_notification_service.dart'
    if (dart.library.html) 'package:therayu_user/services/call_notification_service_stub.dart';
import 'package:therayu_user/services/msg91_otp_service.dart';
import 'package:therayu_user/auth/login.dart';
import 'package:therayu_user/auth/onboarding.dart';
import 'package:therayu_user/auth/signup.dart';
import 'package:therayu_user/auth/verify_otp.dart';
import 'package:therayu_user/auth/verify_email_otp.dart';
import 'package:therayu_user/blocs/home/home_bloc.dart';
import 'package:therayu_user/blocs/home/home_event.dart';
import 'package:therayu_user/blocs/lab/lab_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_event.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';
import 'package:therayu_user/screens/help_center_page.dart';
import 'package:therayu_user/screens/instructor_profile_screen.dart';
import 'package:therayu_user/screens/pill_list_screen.dart';
import 'package:therayu_user/screens/user_profile_main_screen.dart';
import 'package:therayu_user/screens/patient_profile_screen/patient_profile_screen.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/l10n/locale_controller.dart';
import 'blocs/schedule/schedule_bloc.dart';
import 'blocs/schedule/schedule_event.dart';
import 'screens/bottom_nav_bar.dart';
import 'screens/splash_screen.dart';
import 'screens/yoga_main_components/course_details_screen.dart';
import 'screens/yoga_main_screen.dart';
// import 'feedback_page.dart';
// import 'about_app_page.dart';
import 'screens/feedback_page.dart';
import 'screens/about_app_page.dart';
import 'screens/chat_screen.dart';
import 'screens/video_call_screen.dart';
// Screens that were navigated to via pushNamed but never registered — wiring
// them here so those buttons actually work.
import 'screens/notifications_screen.dart';
import 'screens/doctor_details_main_screen.dart';
import 'screens/book_appointment_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/enrollment_success_screen.dart';
import 'screens/exercise_library/exercise_library_screen.dart';
import 'screens/exercise_library/exercise_detail_screen.dart';
import 'screens/user_settings/user_settings_hub_screen.dart';
import 'screens/user_settings/app_settings_screen.dart';
import 'screens/user_settings/edit_profile_screen.dart';
import 'screens/lab/lab_list_screen.dart';
import 'screens/lab/lab_tests_screen.dart';
import 'screens/lab/lab_booking_screen.dart';
import 'screens/lab/lab_payment_screen.dart';
import 'screens/yoga_main_components/yoga_enroll_calendar_screen.dart';

void main() {
  // Guard the whole app so async errors are reported, never silent crashes.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    ErrorReporter.install();
    try {
      CallNotificationService.initCommunicationPort();
      Msg91OtpService.init();
    } catch (e, s) {
      ErrorReporter.report(e, s, context: 'startup-init');
    }
    // Only Firebase core has to be ready before the first frame (the splash
    // screen starts call listening). Bounded so it can never hold the white
    // launch screen.
    try {
      // Web needs explicit options (Android reads google-services.json);
      // without them Firebase stays off on web.
      if (!kIsWeb || webPushConfigured) {
        await Firebase.initializeApp(
          options: kIsWeb ? webFirebaseOptions : null,
        ).timeout(const Duration(seconds: 5));
      }
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
            firebaseMessagingBackgroundHandler);
      }
    } catch (e, s) {
      ErrorReporter.report(e, s, context: 'firebase-init');
    }
    runApp(
      ProviderScope(
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => HomeBloc()..add(LoadHomeData()),
              lazy: true,
            ),
            BlocProvider(
              create: (_) => ScheduleBloc()..add(LoadSchedule()),
              lazy: true,
            ),
            BlocProvider(
              create: (_) => LabBloc()..add(LoadLabs()),
              lazy: true,
            ),
            BlocProvider(
              create: (_) => UserProfileBloc()..add(LoadUserProfileData()),
              lazy: true,
            ),
          ],
          child: const LifecycleReactor(child: MyApp()),
        ),
      ),
    );
    unawaited(_initAfterFirstFrame());
  }, (error, stack) => ErrorReporter.report(error, stack, context: 'zone'));
}

/// Permission prompts and notification setup. These used to run before
/// runApp, so a permission dialog or Play Services call that never returned
/// (seen on Pixel / Android 17) left the app stuck on the white launch screen.
Future<void> _initAfterFirstFrame() async {
  await WidgetsBinding.instance.endOfFrame;
  try {
    await NotificationService.initialize();
    await NotificationService.requestPermission();
  } catch (e, s) {
    ErrorReporter.report(e, s, context: 'notification-init');
  }
  try {
    await PushNotificationService.instance.init();
    unawaited(PushNotificationService.instance.registerToken());
  } catch (e, s) {
    ErrorReporter.report(e, s, context: 'fcm-init');
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      title: 'User App',
      debugShowCheckedModeBanner: false,
      navigatorKey: CallNotificationService.navigatorKey,
      theme: AppConstant.themeData,
      // Multilingual: English / हिंदी / मराठी. Locale comes from the on-device
      // preference (localeProvider); switching rebuilds the whole app instantly.
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Every screen is laid out inside ResponsiveShell: it clamps the browser
      // font scale, scales the UI down on sub-360-px phones, and centres the
      // phone-shaped layout on tablet/desktop windows instead of stretching it.
      builder: (context, child) => ResponsiveShell(
        child: ConnectivityBanner(
          child: WebPushPrompt(child: child ?? const SizedBox.shrink()),
        ),
      ),
      initialRoute: "/",
      // CR2: shared doctor links arrive as https://therayu.com/dr/{id}. Flutter
      // built-in deep linking hands the path here; open the same doctor profile
      // screen the app uses everywhere else.
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        final match = RegExp(r'^/dr/(\d+)').firstMatch(name);
        if (match != null) {
          final doctorId = int.tryParse(match.group(1)!);
          if (doctorId != null) {
            return MaterialPageRoute(
              builder: (_) => DoctorDetailsMainScreen(doctorId: doctorId),
              settings: settings,
            );
          }
        }
        return null; // fall through to the routes table below
      },
      routes: {
        '/': (context) => const ConsentScreen(child: SplashScreen()),
        'login': (context) => const Login(),
        'signup': (context) => const Signup(),
        'verify_otp': (context) => const VerifyOtpScreen(),
        'verify_email_otp': (context) => const VerifyEmailOtpScreen(),
        'create_user': (context) => const PatientProfileScreen(),
        'home': (context) => const BottomNavBar(),
        'yoga_main': (context) => const YogaMainScreen(),
        'instructor_profile': (context) => const InstructorProfileScreen(),
        'course_details': (context) => const CourseDetailsScreen(),
        'user_profile': (context) => const UserProfileMainScreen(),
        'feedback': (context) => const FeedbackPage(),
        'about_app': (context) => const AboutAppPage(),
        'pill_remainder': (context) => PillReminderScreen(),
        'help_center': (context) => const HelpCenterPage(),
        'onboarding': (context) => const OnboardingScreen(),
        'chat': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ChatScreen(
            appointmentId: args['appointmentId'] as int,
            doctorName: args['doctorName'] as String,
          );
        },
        'video_call': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return VideoCallScreen(
            meetingId: args['meetingId'] as String,
            wsUrl: args['wsUrl'] as String,
            doctorName: args['doctorName'] as String,
            appointmentId: args['appointmentId'] as int?,
          );
        },
        // --- Previously-unregistered routes (their buttons did nothing) ---
        'notifications': (context) => const NotificationsScreen(),
        'doctor_details': (context) => DoctorDetailsMainScreen(
              doctorId: ModalRoute.of(context)!.settings.arguments as int,
            ),
        'book_appointment': (context) => const BookAppointmentScreen(),
        'payment': (context) => const PaymentScreen(),
        'enrollment_success': (context) => const EnrollmentSuccessScreen(),
        'exercise_library': (context) => const ExerciseLibraryScreen(),
        'exercise_detail': (context) => const ExerciseDetailScreen(),
        'user_settings_hub': (context) => const UserSettingsHubScreen(),
        'app_settings': (context) => const AppSettingsScreen(),
        'edit_profile': (context) => const EditProfileScreen(),
        'lab_list': (context) => const LabListScreen(),
        'lab_tests': (context) => const LabTestsScreen(),
        'lab_booking': (context) => const LabBookingScreen(),
        'lab_payment': (context) => const LabPaymentScreen(),
        'yoga_enroll_calendar': (context) => const YogaEnrollCalendarScreen(),
      },
      // Safety net: a tap on any route we forgot to register lands on a clear
      // screen instead of silently doing nothing / throwing.
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Coming soon')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'This screen ("${settings.name}") isn\'t available yet.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
