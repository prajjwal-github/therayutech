import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:therayu_doctor/services/msg91_otp_service.dart';
import 'package:therayu_doctor/services/push_notification_service.dart';
import 'package:therayu_doctor/components/connectivity_banner.dart';
import 'package:therayu_doctor/components/web_push_prompt.dart';
import 'package:therayu_doctor/utils/firebase_web_config.dart';
import 'package:therayu_doctor/utils/responsive.dart';
import 'package:therayu_doctor/utils/error_reporter.dart';
import 'package:therayu_doctor/widgets/lifecycle_reactor.dart';
import 'package:therayu_doctor/screens/consent_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:therayu_doctor/doctor_app/auth/onboarding.dart';
import 'package:therayu_doctor/doctor_app/auth/login.dart';
import 'package:therayu_doctor/doctor_app/auth/verify_otp.dart';
import 'package:therayu_doctor/doctor_app/auth/verify_email_otp.dart';
import 'package:therayu_doctor/doctor_app/auth/signup.dart';
import 'package:therayu_doctor/bottom_navigation_bar.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/My_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/dashboard_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/demo_ai_video.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/dr_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/splash_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/edit_profile_hub.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_completion_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/UpdateDoctorProfile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/subscription_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/live_consultation.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/ayurvedic_assessments_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/physiotherapy_assessment.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_reports/patient_list.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_reports/patient_report.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/role_selector.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/upcoming_appointments.dart';
import 'package:therayu_doctor/yoga_app/pages/yoga_onboarding.dart';
import 'package:therayu_doctor/yoga_app/pages/update_yoga_profile.dart';
import 'package:therayu_doctor/yoga_app/pages/dashboard.dart';
import 'package:therayu_doctor/yoga_app/pages/add_course/list_courses.dart';
import 'package:therayu_doctor/yoga_app/pages/live_course/course_dashboard.dart';
import 'package:therayu_doctor/yoga_app/pages/student_list.dart';
import 'package:therayu_doctor/yoga_app/pages/student_medical_details.dart';
import 'package:therayu_doctor/yoga_bottom_navigation_bar.dart';
import 'doctor_app/blocs/clinic/clinic_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_bloc.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_library.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_final_routine.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/create_custom_exercise.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/create_physio_exercise.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/prescription_form_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/treatment_plan/treatment_plan_hub.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/progressive_assessment/progressive_assessment_screen.dart';
import 'package:therayu_doctor/utils/route_observer.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_chat_screen.dart';
import 'package:therayu_doctor/services/local_notification_service.dart';

void main() {
  // Run the whole app inside a guarded zone so no async error can crash it
  // silently; pair it with Flutter/platform error hooks (ErrorReporter).
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    ErrorReporter.install();
    Msg91OtpService.init();
    // Firebase core only; bounded so it can never hold the white launch screen.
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
          providers: [BlocProvider(create: (context) => ClinicBloc(), lazy: true)],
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
  // On-device appointment reminders (15 & 5 minutes before).
  try {
    await LocalNotificationService.instance.init();
    await LocalNotificationService.instance.requestPermissions();
  } catch (e, s) {
    ErrorReporter.report(e, s, context: 'notification-init');
  }
  // Firebase Cloud Messaging — pushes that arrive even when the app is closed.
  try {
    await PushNotificationService.instance.init();
    // Register the device token if a session already exists; also re-run
    // after a fresh login (see AuthApis.signIn).
    unawaited(PushNotificationService.instance.registerToken());
  } catch (e, s) {
    ErrorReporter.report(e, s, context: 'fcm-init');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doctor App',
      debugShowCheckedModeBanner: false,
      // CR17: lets a tapped push route without a BuildContext.
      navigatorKey: pushNavigatorKey,
      // Every screen is laid out inside ResponsiveShell: it clamps the browser
      // font scale, scales the UI down on sub-360-px phones, and centres the
      // phone-shaped layout on tablet/desktop windows instead of stretching it.
      builder: (context, child) => ResponsiveShell(
        child: ConnectivityBanner(
          child: WebPushPrompt(child: child ?? const SizedBox.shrink()),
        ),
      ),
      theme: ThemeData(
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF35A5B1),
          primary: const Color(0xFF35A5B1),
          secondary: const Color(0xFF0A3547),
          surface: Colors.white,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        ),
        textTheme: const TextTheme(
          displayLarge:  TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: Color(0xFF0A3547)),
          displayMedium: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Color(0xFF0A3547)),
          displaySmall:  TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Color(0xFF0A3547)),
          headlineLarge: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: Color(0xFF0A3547)),
          headlineMedium:TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Color(0xFF0A3547)),
          headlineSmall: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Color(0xFF0A3547)),
          titleLarge:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 18, color: Color(0xFF0A3547)),
          titleMedium:   TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 16, color: Color(0xFF0A3547)),
          titleSmall:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 14, color: Color(0xFF0A3547)),
          bodyLarge:     TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w400, fontSize: 16, color: Color(0xFF0A3547)),
          bodyMedium:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w400, fontSize: 14, color: Color(0xFF0A3547)),
          bodySmall:     TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w400, fontSize: 12, color: Color(0xFF5D5D5D)),
          labelLarge:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
          labelMedium:   TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 12, color: Color(0xFF0A3547)),
          labelSmall:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w400, fontSize: 10, color: Color(0xFF5D5D5D)),
        ),
        // App bars are white across the app, so the back arrow / title must be
        // dark to stay visible (a white-on-white icon was tappable but
        // invisible). Screens that want a coloured bar set their own white
        // foreground explicitly and are unaffected.
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0A3547),
          surfaceTintColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Color(0xFF0A3547),
          ),
          iconTheme: IconThemeData(color: Color(0xFF0A3547)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF35A5B1),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            minimumSize: const Size.fromHeight(52),
            elevation: 4,
            shadowColor: const Color(0xFF35A5B1).withAlpha(100),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF35A5B1),
            side: const BorderSide(color: Color(0xFF35A5B1)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            minimumSize: const Size.fromHeight(52),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF35A5B1),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F8FA),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xFF9E9E9E),
          ),
          labelStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xFF5D5D5D),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF35A5B1), width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFF44336)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFF44336), width: 1.5),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFE0F7FA),
          selectedColor: const Color(0xFF35A5B1),
          labelStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0A3547),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFEEEEEE),
          thickness: 1,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFEEEEEE)),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF35A5B1),
          unselectedItemColor: Color(0xFF939393),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
      ),
      // CR4: lets the live consultation detect being covered by a pushed
      // route (e.g. the assessment) and raise its ongoing-call banner.
      navigatorObservers: [appRouteObserver],
      initialRoute: '/',
      routes: {
        '/': (context) => const ConsentScreen(child: SplashScreen()),
        'role_selector': (context) => RoleSelector(),
        'signup': (context) => const Signup(),
        'login': (context) => const Login(),
        'verify_otp': (context) => const VerifyOtpScreen(),
        'verify_email_otp': (context) => const VerifyEmailOtpScreen(),

        // Doctor routes
        'dashboard-profile': (context) => const DashbordProfileScreen(),
        'onboarding': (context) => const Onboarding(),
        'update_doctor_profile': (context) => const UpdateDoctorProfile(),
        'subscription': (context) => const SubscriptionScreen(),
        'upcoming_appointments': (context) => const UpcomingAppointments(),
        'home': (context) => const BottomNavBar(),
        'live_consultation': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return LiveConsultation(
            appointmentId: args['appointmentId'] as int,
            meetingId: args['meetingId'] as String,
            wsUrl: args['wsUrl'] as String,
            patientName: args['patientName'] as String,
            patientCondition: args['patientCondition'] as String,
            appointmentDateTime: args['appointmentDateTime'] as DateTime,
          );
        },
        'ayurvedic_assessment': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return AyurvedicAssessmentsScreen(
            appointmentId: args?['appointmentId'] as int? ?? 0,
            patientId: args?['patientId'] as int? ?? 0,
          );
        },
        'physiotherapy_assessment': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return PhysiotherapyAssessment(
            appointmentId: args?['appointmentId'] as int? ?? 0,
            patientId: args?['patientId'] as int? ?? 0,
            // Open straight into the assessment picked in the picker.
            subType: args?['subType'] as String? ?? 'Clinical',
          );
        },
        'assign_exercise': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          final appointmentId = args?['appointmentId'] as int?;
          final assessmentType = args?['assessmentType'] as String?;
          return BlocProvider(
            create: (_) => ExerciseLibraryBloc(),
            child: Navigator(
              onGenerateRoute: (settings) {
                switch (settings.name) {
                  case 'final_routine':
                    return MaterialPageRoute(builder: (_) => ExerciseFinalRoutine(appointmentId: appointmentId, assessmentType: assessmentType), settings: settings);
                  case 'create_custom_exercise':
                    return MaterialPageRoute(builder: (_) => const CreateCustomExercise(), settings: settings);
                  case 'create_physio_exercise':
                    return MaterialPageRoute(builder: (_) => const CreatePhysioExercise(), settings: settings);
                  default:
                    return MaterialPageRoute(builder: (_) => const ExerciseLibraryPage(), settings: settings);
                }
              },
            ),
          );
        },
        // CR8: Exercise Gallery — read-only reference (browse only, no prescribe).
        'exercise_gallery': (context) => BlocProvider(
              create: (_) => ExerciseLibraryBloc(),
              child: Navigator(
                onGenerateRoute: (settings) {
                  switch (settings.name) {
                    case 'create_custom_exercise':
                      return MaterialPageRoute(
                          builder: (_) => const CreateCustomExercise(),
                          settings: settings);
                    case 'create_physio_exercise':
                      return MaterialPageRoute(
                          builder: (_) => const CreatePhysioExercise(),
                          settings: settings);
                    default:
                      return MaterialPageRoute(
                          builder: (_) =>
                              const ExerciseLibraryPage(browseOnly: true),
                          settings: settings);
                  }
                },
              ),
            ),
        'doctor_profile': (context) => DrProfile(),
        // CR1: sectioned profile editor (every field editable except mobile).
        'edit_profile': (context) => const EditProfileHub(),
        'profile_completion': (context) => const ProfileCompletionScreen(),
        'patient_list': (context) => PatientListScreen(),
        'patient_report': (context) => PatientsReportScreen(),
        'patient_profile': (context) {
          final userId = ModalRoute.of(context)!.settings.arguments as int? ?? 0;
          return PatientProfileScreen(userId: userId);
        },
        'prescription_form': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return PrescriptionFormScreen(appointmentId: args?['appointmentId'] as int? ?? 0);
        },
        // CR10: Treatment plan hub — Exercise / Meditation / Medicine.
        'treatment_plan': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return TreatmentPlanHub(
            appointmentId: args?['appointmentId'] as int? ?? 0,
            patientId: args?['patientId'] as int?,
          );
        },
        // CR14: Progressive (follow-up) assessment.
        'progressive_assessment': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return ProgressiveAssessmentScreen(
            appointmentId: args?['appointmentId'] as int? ?? 0,
          );
        },
        'chat': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return DoctorChatScreen(
            appointmentId: args['appointmentId'] as int,
            patientName: args['patientName'] as String,
          );
        },
        'settings': (context) => Settings(),
        'demo_ai_video': (context) =>
            DemoAiVideo(isCameraEnabled: true, isMicrophoneEnabled: false),

        // Yoga routes
        'yoga_onboarding': (context) => const YogaOnboarding(),
        'update_yoga_profile': (context) => const UpdateYogaProfile(),
        'yoga_dashboard': (context) => const Dashboard(),
        // 'yoga_profile': (context) => const YogaProfile(),
        // 'settings': (context) => const Settings(),
        'yoga_home': (context) => const YogaBottomNavBar(),
        // 'notifications': (context) => const Notifications(),
        // "today's_schedule": (context) => const TodaysSchedule(),
        // 'reschedule': (context) => const Reschedule(),
        'courses': (context) =>
            const CourseLibrary(selectedExerciseIndices: {}),
        // 'create_course': (context) => const CreateCourse(),
        'yoga_live_consultation': (context) => const CourseDashboard(),
        'yoga_students': (context) => const YogaStudentListScreen(),
        'yoga_student_medical_details': (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>?;
          return YogaStudentMedicalDetails(
            userId: args?['userId'] as int? ?? 0,
            studentName: args?['studentName'] as String? ?? 'Student',
            location: args?['location'] as String?,
            patientId: args?['patientId'] as String?,
            profileImageUrl: args?['profileImageUrl'] as String?,
          );
        },
      },
    );
  }
}
