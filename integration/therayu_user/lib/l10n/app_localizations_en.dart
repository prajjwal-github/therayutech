// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Therayu';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get languageMarathi => 'Marathi';

  @override
  String get languageNativeEnglish => 'English';

  @override
  String get languageNativeHindi => 'हिंदी';

  @override
  String get languageNativeMarathi => 'मराठी';

  @override
  String get languageApplied => 'Language updated';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionOk => 'OK';

  @override
  String get actionSeeAll => 'See All';

  @override
  String get actionBook => 'Book';

  @override
  String get actionDownload => 'Download';

  @override
  String get actionViewDocument => 'View Document';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get navHome => 'Home';

  @override
  String get navYoga => 'Yoga';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navConsult => 'Consult';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeOurServices => 'Our Services';

  @override
  String get homeUpcomingAppointments => 'Upcoming Appointments';

  @override
  String get servicePhysiotherapy => 'Physiotherapy';

  @override
  String get serviceAyurvedic => 'Ayurvedic';

  @override
  String get serviceExercise => 'Exercise';

  @override
  String get serviceMedicine => 'Medicine';

  @override
  String get serviceAssessments => 'Assessments';

  @override
  String get serviceLabTests => 'Lab Tests';

  @override
  String get serviceDocuments => 'Documents';

  @override
  String get serviceYoga => 'Yoga';

  @override
  String get serviceLabReports => 'Lab Reports';

  @override
  String get comingSoonYogaBody =>
      'Yoga sessions are on their way.\nStay tuned for updates!';

  @override
  String get comingSoonLabBody =>
      'Lab test booking is on its way.\nStay tuned for updates!';

  @override
  String get reportsTitle => 'Medical Reports';

  @override
  String get reportsDiagnostic => 'Diagnostic Reports';

  @override
  String get reportsClinical => 'Clinical Tests';

  @override
  String get reportsNone => 'No reports available';

  @override
  String get reportDownloading => 'Downloading…';

  @override
  String get reportSaved => 'Saved to your device.';

  @override
  String get reportDownloadFailed => 'Couldn\'t download. Try again.';

  @override
  String get reportsDownloadSummary => 'Download Reports Summary';

  @override
  String get reportFieldType => 'Type';

  @override
  String get reportFieldReportedBy => 'Reported By';

  @override
  String get reportFieldDate => 'Date';

  @override
  String get reportFieldFile => 'File';

  @override
  String get scheduleLoadError => 'Could not load schedule';

  @override
  String get scheduleConnectionRetry =>
      'Please check your connection and try again.';

  @override
  String get actionTryAgain => 'Try Again';

  @override
  String get schedulePickDate => 'Tap the calendar to pick a date';

  @override
  String get scheduleShowingPrefix => 'Showing';

  @override
  String get scheduleClear => 'Clear';

  @override
  String get scheduleNoPast => 'No past appointments';

  @override
  String get scheduleNoPastBody => 'Your appointment history will appear here.';

  @override
  String get tabAll => 'All';

  @override
  String get tabLabScans => 'Lab & Scans';

  @override
  String get tabDoctor => 'Doctor';

  @override
  String get tabHistory => 'History';

  @override
  String get scheduleNoAppointments => 'No Appointments Yet';

  @override
  String get scheduleNoAppointmentsBody =>
      'Your upcoming appointments will appear here.\nBook a session to get started.';

  @override
  String get findDoctors => 'Find Doctors';

  @override
  String get chatWithDoctor => 'Chat with Doctor';

  @override
  String get viewConsultationDetails => 'View Consultation Details';

  @override
  String get actionRate => 'Rate';

  @override
  String get actionChat => 'Chat';

  @override
  String get joinCall => 'Join Call';

  @override
  String get actionReschedule => 'Reschedule';

  @override
  String get rateAppointmentTitle => 'Rate your appointment';

  @override
  String rateSessionQuestion(Object name) {
    return 'How was your session with $name?';
  }

  @override
  String get commentOptional => 'Leave a comment (optional)';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get reviewSubmitted => 'Review submitted. Thank you!';

  @override
  String get reviewFailed => 'Could not submit review. Try again.';

  @override
  String get chatUnavailable => 'Chat is not available for this appointment';

  @override
  String get callNotStarted => 'Call has not been started by the doctor yet';

  @override
  String get bookingTitle => 'Booking';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get confirmingInPerson => 'Confirming your in-person appointment…';

  @override
  String get bookingSummary => 'Booking Summary';

  @override
  String get summaryTime => 'Time';

  @override
  String get summaryMode => 'Mode';

  @override
  String get modeOnline => 'Online';

  @override
  String get modeInPerson => 'In-Person';

  @override
  String get consultationFee => 'Consultation Fee';

  @override
  String get taxLabel => 'Tax (7.5%)';

  @override
  String get totalLabel => 'Total';

  @override
  String get securePayment => 'Secure Payment';

  @override
  String get securePaymentBody =>
      'You\'ll choose Card, UPI, or Wallet on the next secure screen.';

  @override
  String proceedToPay(Object amount) {
    return 'Proceed to Pay ₹$amount';
  }

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String doctorNamed(Object name) {
    return 'Dr. $name';
  }

  @override
  String get weeklyPlanTitle => 'Make this a weekly plan?';

  @override
  String get weeklyPlanBody =>
      'Book the same day & time for the next few weeks. You pay for each session as you attend it — nothing extra is charged now.';

  @override
  String get noThanks => 'No thanks';

  @override
  String weeksCount(Object count) {
    return '$count weeks';
  }

  @override
  String bookedMoreSessions(Object count) {
    return 'Booked $count more weekly sessions.';
  }

  @override
  String bookedSomeUnavailable(Object booked, Object total) {
    return 'Booked $booked of $total — some slots were unavailable.';
  }

  @override
  String get bookingFailed =>
      'Couldn\'t complete your booking. Please try again.';

  @override
  String get paymentFailed => 'Payment failed. Please try again.';

  @override
  String get paymentReceivedBookingFailed =>
      'Payment received but booking failed. Please contact support.';

  @override
  String get bookingConfirmed => 'Booking Confirmed!';

  @override
  String bookingConfirmedBody(Object name) {
    return 'Your appointment with Dr. $name has been booked successfully.';
  }

  @override
  String get actionDone => 'Done';

  @override
  String get physioAyurvedaTitle => 'Physio and Ayurveda';

  @override
  String get findADoctor => 'Find a doctor';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabTreatment => 'Treatment';

  @override
  String get catOrthopedic => 'Orthopedic';

  @override
  String get catNeurological => 'Neurological';

  @override
  String get catPediatric => 'Pediatric';

  @override
  String get catSports => 'Sports';

  @override
  String get catAyurveda => 'Ayurveda';

  @override
  String get catPanchkarma => 'Panchkarma';

  @override
  String get catShalakyatantra => 'Shalakyatantra';

  @override
  String get catBalroga => 'Balroga';

  @override
  String get catStriroga => 'Striroga';

  @override
  String get catManasikRog => 'Manasik rog';

  @override
  String get topDoctors => 'Top Doctors';

  @override
  String get doctorsLoadFailed => 'Couldn\'t load doctors. Please try again.';

  @override
  String get noTopDoctors => 'No top doctors available yet.';

  @override
  String yearsExpShort(Object years) {
    return '$years yrs exp';
  }

  @override
  String get findADoctorTitle => 'Find a Doctor';

  @override
  String get searchDoctorsHint => 'Search by name, specialty or city';

  @override
  String get findingDoctors => 'Finding doctors for you…';

  @override
  String get doctorsLoadConnFailed =>
      'We couldn\'t load doctors. Please check your connection.';

  @override
  String get noDoctorsFound => 'No doctors found';

  @override
  String noResultsFor(Object label) {
    return 'No results for $label. Try a different name or specialty.';
  }

  @override
  String get recentlyViewed => 'Recently Viewed';

  @override
  String get allDoctors => 'All Doctors';

  @override
  String get perVisit => 'per visit';

  @override
  String get doctorDetailsTitle => 'Doctor Details';

  @override
  String get doctorDetailsLoadFailed => 'Couldn\'t load doctor details.';

  @override
  String feeOnlineClinic(Object online, Object clinic) {
    return '₹$online online · ₹$clinic clinic';
  }

  @override
  String consultationAmount(Object amount) {
    return 'Consultation: ₹$amount';
  }

  @override
  String get consultationFeeNotSet => 'Consultation fee not set';

  @override
  String get errorLoadingData => 'Error loading data';

  @override
  String get tabDetails => 'Details';

  @override
  String get tabAvailability => 'Availability';

  @override
  String get tabReview => 'Review';

  @override
  String get cantFindSlot => 'Can\'t find a slot? ';

  @override
  String get joinWaitlist => 'Join waitlist';

  @override
  String get waitlistJoined =>
      'You\'re on the waitlist. We\'ll notify you when a slot opens.';

  @override
  String get waitlistFailed => 'Couldn\'t join the waitlist. Try again.';

  @override
  String get loadingAvailability => 'Loading availability…';

  @override
  String get availabilityLoadFailed => 'Couldn\'t load availability.';

  @override
  String get doctorNotAvailableDay => 'Doctor is not available on this day';

  @override
  String availableOnDays(Object days) {
    return 'Available on: $days';
  }

  @override
  String get completeProfileTitle => 'Complete your profile';

  @override
  String get completeProfileBody =>
      'Please complete your profile before booking an appointment.';

  @override
  String get actionLater => 'Later';

  @override
  String get completeNow => 'Complete now';

  @override
  String noModeSlots(Object mode) {
    return 'No $mode slots available\nfor this day';
  }

  @override
  String get selectDayTime => 'Select Day and Time';

  @override
  String get legendAvailable => 'Available';

  @override
  String get legendBooked => 'Booked';

  @override
  String get legendSoon => 'Soon';

  @override
  String selectedSlot(Object time) {
    return 'Selected: $time';
  }

  @override
  String get bookAppointment => 'Book Appointment';

  @override
  String get doctorInfoUnavailable => 'Doctor information is not available.';

  @override
  String get statPatients => 'Patients';

  @override
  String statYears(Object years) {
    return '$years Years';
  }

  @override
  String get statExperience => 'Experience';

  @override
  String get statRating => 'Rating';

  @override
  String get ratingNew => 'New';

  @override
  String get licensingRegistration => 'Licensing / Registration';

  @override
  String get licenseQualification => 'Qualification';

  @override
  String get licenseNumberLabel => 'License No.';

  @override
  String get licenseIssuedBy => 'Issued by';

  @override
  String get licenseIssueDate => 'Issue Date';

  @override
  String get aboutDoctor => 'About Doctor';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileLoadFailed =>
      'Couldn\'t load your profile. Please try again.';

  @override
  String get labelHeight => 'Height';

  @override
  String get labelWeight => 'Weight';

  @override
  String get labelAge => 'Age';

  @override
  String get labelBmi => 'BMI';

  @override
  String bmiWithCategory(Object category) {
    return 'BMI · $category';
  }

  @override
  String ageYrs(Object age) {
    return '$age yrs';
  }

  @override
  String get bmiUnderweight => 'Underweight';

  @override
  String get bmiHealthy => 'Healthy';

  @override
  String get bmiOverweight => 'Overweight';

  @override
  String get bmiObese => 'Obese';

  @override
  String get tabPersonalProfile => 'Personal Profile';

  @override
  String get tabDoctorDiagnosis => 'Doctor Diagnosis';

  @override
  String get tabTreatmentPlan => 'Treatment Plan';

  @override
  String get tabProgressUpdate => 'Progress Update';

  @override
  String get noUserData => 'No User Data!';

  @override
  String get statVisitsDone => 'Visits Done';

  @override
  String get statLastVisit => 'Last Visit';

  @override
  String get statHealthRating => 'Health Rating';

  @override
  String get healthSummary => 'Health Summary';

  @override
  String get summaryIssue => 'Issue';

  @override
  String get summaryAllergies => 'Allergies';

  @override
  String get summaryMedications => 'Medications';

  @override
  String get summaryLifeStyle => 'Life Style';

  @override
  String get summarySleepDuration => 'Sleep Duration';

  @override
  String sleepHours(Object min, Object max) {
    return '$min - $max hrs';
  }

  @override
  String get noHealthSummary => 'No health summary recorded yet';

  @override
  String get previousReports => 'Previous Reports';

  @override
  String get noReportsUploaded => 'No reports uploaded yet';

  @override
  String get labelReport => 'Report';

  @override
  String get viewAssessment => 'View Assessment';

  @override
  String get diagNoTitle => 'No diagnosis yet';

  @override
  String get diagNoBody =>
      'Your doctor\'s diagnosis will appear here after your first consultation.';

  @override
  String get downloadConsultationSummary => 'Download Consultation Summary';

  @override
  String get downloadPrescription => 'Download Prescription (Rx)';

  @override
  String get diagnosisSummary => 'Diagnosis Summary';

  @override
  String get diagCondition => 'Condition';

  @override
  String get diagAffectedArea => 'Affected Area';

  @override
  String get diagSeverity => 'Severity';

  @override
  String get labelDuration => 'Duration';

  @override
  String durationMonths(Object count) {
    return '$count months';
  }

  @override
  String get diagProbableCause => 'Probable Cause';

  @override
  String get prescribedMedicines => 'Prescribed Medicines';

  @override
  String daysCount(Object count) {
    return '$count days';
  }

  @override
  String get tpNoTitle => 'No treatment plan yet';

  @override
  String get tpNoBody =>
      'Your personalised treatment plan will appear here once your doctor creates one.';

  @override
  String get tpConsultingDoctor => 'Consulting Doctor';

  @override
  String get tpPhysiotherapist => 'Physiotherapist';

  @override
  String daysLabel(Object count) {
    return '$count Days';
  }

  @override
  String get tpFrequency => 'Frequency';

  @override
  String sessionsPerWeek(Object count) {
    return '$count sessions/week';
  }

  @override
  String get treatmentSessions => 'Treatment Sessions';

  @override
  String weekN(Object n) {
    return 'Week $n';
  }

  @override
  String get tpFocusArea => 'Focus Area';

  @override
  String get tpKeyExercises => 'Key Exercises';

  @override
  String minsPerDay(Object count) {
    return '$count mins/day';
  }

  @override
  String get yourProgress => 'Your Progress';

  @override
  String percentMovement(Object percent) {
    return '$percent% Movement';
  }

  @override
  String get exerciseAllotted => 'Exercise Allotted';

  @override
  String minShort(Object count) {
    return '$count min';
  }

  @override
  String repsCount(Object count) {
    return '$count Reps';
  }

  @override
  String get markDone => 'Mark done';

  @override
  String get markNotDone => 'Mark not done';

  @override
  String get meditationsAllotted => 'Meditations Allotted';

  @override
  String get tpReviewDate => 'Review Date';

  @override
  String get tpTip => 'TIP';

  @override
  String get painLevelChart => 'Pain Level Chart';

  @override
  String get progressTracking => 'Progress Tracking';

  @override
  String get progExerciseDone => 'Exercise Done';

  @override
  String get overallProgress => 'Overall Progress';

  @override
  String get painReduced => 'Pain Reduced';

  @override
  String get mobilityImproved => 'Mobility Improved';

  @override
  String get forwardBend => 'Forward Bend';

  @override
  String get backwardBend => 'Backward Bend';

  @override
  String get currentProgress => 'Current Progress';

  @override
  String get painLevel => 'Pain Level';

  @override
  String get mobility => 'Mobility';

  @override
  String xOfTen(Object value) {
    return '$value of 10';
  }

  @override
  String get lastWeek => 'Last Week';

  @override
  String get previousVisit => '(Previous visit)';

  @override
  String get progProgress => 'Progress';

  @override
  String get functionActivity => 'Function Activity';

  @override
  String get focus => 'Focus';

  @override
  String get improvement => 'Improvement';

  @override
  String get logTodaysProgress => 'Log Today\'s Progress';

  @override
  String painLevelValue(Object value) {
    return 'Pain Level: $value / 10';
  }

  @override
  String get selectMobility => 'Select mobility';

  @override
  String get mobFull => 'Full';

  @override
  String get mobGood => 'Good';

  @override
  String get mobModerate => 'Moderate';

  @override
  String get mobLimited => 'Limited';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get actionSubmit => 'Submit';

  @override
  String get authTagline => 'Your care, your schedule';

  @override
  String get loginWelcomeBack => 'Welcome Back to Therayu';

  @override
  String get signupWelcome => 'Welcome to Therayu';

  @override
  String get authEnterPhone =>
      'Enter your phone number to continue as a patient';

  @override
  String get sending => 'Sending...';

  @override
  String get getOtp => 'Get OTP';

  @override
  String get orDivider => 'or';

  @override
  String get signInBiometrics => 'Sign in with Biometrics';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get signupAction => 'Signup';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get loginAction => 'Login';

  @override
  String get googleSignIn => 'Google Sign In';

  @override
  String get appleSignIn => 'Apple Sign In';

  @override
  String get socialSignInBody =>
      'This option needs extra setup. Please use your mobile number to continue for now.';

  @override
  String get verifyOtpTitle => 'Verify OTP';

  @override
  String otpSentTo(Object last5) {
    return 'We\'ve sent a 6-digit code to +91 XXXXX $last5';
  }

  @override
  String get changeNumber => 'Change number';

  @override
  String get verifyAction => 'Verify';

  @override
  String get verifying => 'Verifying...';

  @override
  String resendOtpIn(Object seconds) {
    return 'Resend OTP in ${seconds}s';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get enterValidOtp => 'Please enter valid OTP';

  @override
  String get onboardSkip => 'Skip';

  @override
  String get onboard1Title => 'Holistic Care for Bones & Muscles';

  @override
  String get onboard1Lead =>
      'A unique blend of modern science and ancient wisdom.';

  @override
  String get onboard1Body =>
      'Welcome to Therayu. We bridge the gap between clinical physiotherapy, restorative Yoga, and healing Ayurveda to relieve pain, reduce stiffness, and rebuild your structural strength from the inside out.';

  @override
  String get onboard2Title => 'Your Smart AI Movement Coach';

  @override
  String get onboard2Lead =>
      'Real-time form correction right through your screen.';

  @override
  String get onboard2Body =>
      'No more guessing games. Our advanced AI camera system tracks your exercises and yoga poses as you perform them, instantly correcting your alignment to ensure complete safety and injury prevention.';

  @override
  String get onboard3Title => 'Track Your Transformation';

  @override
  String get onboard3Lead =>
      'Watch your flexibility, strength, and mobility return.';

  @override
  String get onboard3Body =>
      'Stay motivated with clear, intuitive progress tracking. Celebrate every milestone as your pain levels drop, your range of motion increases, and your body gets stronger every single day.';

  @override
  String get mobileHint => 'Enter mobile number';

  @override
  String get phoneRequired => 'Please enter a phone number.';

  @override
  String get phoneInvalid => 'Please enter a valid phone number.';

  @override
  String get secPersonalInfo => 'Personal Information';

  @override
  String get secHealthWellness => 'Health & Wellness';

  @override
  String get secLab => 'Lab';

  @override
  String get secConsultations => 'Consultations';

  @override
  String get secPayments => 'Payments';

  @override
  String get secNotifications => 'Notifications';

  @override
  String get secSupport => 'Support';

  @override
  String get secAccount => 'Account';

  @override
  String get rowEditProfile => 'Edit Profile';

  @override
  String get rowEditProfileSub => 'Name, email, Address';

  @override
  String get rowMedicalHistory => 'Medical History';

  @override
  String get rowMedicalHistorySub => 'Diagnosis, reports & progress';

  @override
  String get rowDocuments => 'Documents';

  @override
  String get rowDocumentsSub => 'Files shared with & by your doctors';

  @override
  String get rowMyMeditations => 'My Meditations';

  @override
  String get rowMyMeditationsSub => 'Assigned by your doctor';

  @override
  String get rowExercisePrefs => 'Exercise Preferences';

  @override
  String get rowExercisePrefsSub => 'Workout goals & intensity';

  @override
  String get rowUnderstandCondition => 'Understand Your Condition';

  @override
  String get rowUnderstandConditionSub => 'Do\'s, don\'ts & when to seek help';

  @override
  String get rowMyGoals => 'My Goals';

  @override
  String get rowMyGoalsSub => 'Recovery targets set by your doctor';

  @override
  String get rowProgressPhotos => 'Progress Photos';

  @override
  String get rowProgressPhotosSub => 'Track your recovery visually';

  @override
  String get rowWeeklyCheckin => 'Weekly Check-in';

  @override
  String get rowWeeklyCheckinSub => 'Report your symptoms to your doctor';

  @override
  String get rowMessageDoctor => 'Message My Doctor';

  @override
  String get rowMessageDoctorSub => 'Chat with your doctor between visits';

  @override
  String get rowTreatmentConsent => 'Treatment Consent';

  @override
  String get rowTreatmentConsentSub => 'Review & sign your consent form';

  @override
  String get rowPillReminder => 'Pill Reminder';

  @override
  String get rowPillReminderSub => 'Medicines Reminder';

  @override
  String get rowLabPrefs => 'Lab Result Preferences';

  @override
  String get rowLabPrefsSub => 'Notifications, sharing & report history';

  @override
  String get rowMyAssessments => 'My Assessments';

  @override
  String get rowMyAssessmentsSub =>
      'Physiotherapy, Ayurveda & clinical reports';

  @override
  String get rowConsultSettings => 'Consultation Settings';

  @override
  String get rowConsultSettingsSub => 'Preferred mode, timing & language';

  @override
  String get rowPaymentHistory => 'Payment History';

  @override
  String get rowPaymentHistorySub =>
      'Transactions for appointments, yoga & lab';

  @override
  String get rowHowToUse => 'How to use Therayu';

  @override
  String get rowHowToUseSub => 'A quick guide to every feature';

  @override
  String get rowHelpSupport => 'Help & Support';

  @override
  String get rowFeedback => 'Feedback';

  @override
  String get rowFeedbackSub => 'Share your experience';

  @override
  String get rowAboutApp => 'About App';

  @override
  String get rowPrivacyPolicy => 'Privacy Policy';

  @override
  String get rowTerms => 'Terms of Service';

  @override
  String get logout => 'Log Out';

  @override
  String get toggleEnableNotif => 'Enable Notifications';

  @override
  String get toggleEnableNotifSub => 'Receive push notifications';

  @override
  String get toggleApptReminders => 'Appointment Reminders';

  @override
  String get toggleApptRemindersSub => 'Reminders before upcoming appointments';

  @override
  String get toggleSessionReminders => 'Session Reminders';

  @override
  String get toggleSessionRemindersSub =>
      'Reminders for yoga & exercise sessions';

  @override
  String get defaultPatient => 'Patient';

  @override
  String idLabel(Object id) {
    return 'ID #$id';
  }

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get photoUpdated => 'Profile photo updated.';

  @override
  String get photoUpdateFailed =>
      'Couldn\'t update profile photo. Please try again.';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get settingsSaveFailed => 'Couldn\'t save settings. Please try again.';

  @override
  String get privacyPolicyBody =>
      'Therayu collects and uses your personal and health information solely to provide you with physiotherapy, Ayurveda, and wellness services. Your data is stored securely and is never sold to third parties. You may request deletion of your account and data at any time by contacting support.';

  @override
  String get termsBody =>
      'By using Therayu, you agree to use the platform for lawful health and wellness purposes only. Consultations and recommendations are informational and do not replace professional medical advice. Therayu reserves the right to suspend accounts that violate these terms.';

  @override
  String get actionClose => 'Close';

  @override
  String get logoutConfirm => 'Are you sure you want to log out?';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get required => 'Required';

  @override
  String get profileUpdated => 'Profile updated successfully.';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get epFirstNameReq => 'First Name *';

  @override
  String get epFirstNameHint => 'Enter first name';

  @override
  String get epLastName => 'Last Name';

  @override
  String get epLastNameHint => 'Enter last name';

  @override
  String get epDob => 'Date of Birth';

  @override
  String get epDobHint => 'Select date of birth';

  @override
  String get epGender => 'Gender';

  @override
  String get genderOther => 'Other';

  @override
  String get epBloodGroup => 'Blood Group';

  @override
  String get epBloodGroupHint => 'Select blood group';

  @override
  String get epHealth => 'Health';

  @override
  String get epHeightCm => 'Height (cm)';

  @override
  String get epHeightHint => 'e.g. 170';

  @override
  String get epWeightKg => 'Weight (kg)';

  @override
  String get epWeightHint => 'e.g. 65';

  @override
  String get epAddress => 'Address';

  @override
  String get epAddressLine1 => 'Address Line 1';

  @override
  String get epAddressLine1Hint => 'Street, building, area';

  @override
  String get epCity => 'City';

  @override
  String get epPincode => 'Pincode';

  @override
  String get epPincodeHint => 'Enter pincode';

  @override
  String get cityPickerHint => 'Tap to select city';

  @override
  String get citySearchHint => 'Search city, district or state';

  @override
  String get noCitiesFound => 'No cities found';

  @override
  String get exLibTitle => 'Exercises & Meditation';

  @override
  String get tabMyExercises => 'My Exercises';

  @override
  String exerciseReminderBody(Object count) {
    return 'You have $count exercises to do today. Consult your doctor if anything hurts.';
  }

  @override
  String get exerciseMarkedDone =>
      'Nice work! Marked done — your doctor will see this.';

  @override
  String get couldntUpdate => 'Couldn\'t update. Try again.';

  @override
  String get exercisesLoadError =>
      'Couldn\'t load your exercises. Pull down to retry.';

  @override
  String get noExercisesAssigned =>
      'No exercises assigned yet.\nYour doctor will add them to your treatment plan.';

  @override
  String doctorNote(Object note) {
    return 'Doctor\'s note: $note';
  }

  @override
  String get doneToday => 'Done today';

  @override
  String get markAsDone => 'Mark as done';

  @override
  String get meditationsLoadError =>
      'Couldn\'t load your meditations. Pull down to retry.';

  @override
  String get noMeditationsAssigned =>
      'No meditations assigned yet.\nYour doctor will add them to your treatment plan.';

  @override
  String avoidIf(Object text) {
    return 'Avoid if: $text';
  }

  @override
  String get exerciseNotFound => 'Exercise not found.';

  @override
  String get startGuidedSession => 'Start guided session';

  @override
  String weeksLabel(Object weeks) {
    return '$weeks weeks';
  }

  @override
  String get sectionAbout => 'About';

  @override
  String get howToPerform => 'How to Perform';

  @override
  String get contraindications => 'Contraindications';

  @override
  String get doctorNotesTitle => 'Doctor\'s Notes';

  @override
  String get defaultStep =>
      'Follow the movement as shown, at a slow, controlled pace.';

  @override
  String setComplete(Object count) {
    return 'Set $count complete — great work!';
  }

  @override
  String setLabel(Object count) {
    return 'Set $count';
  }

  @override
  String stepLabel(Object current, Object total) {
    return 'Step $current / $total';
  }

  @override
  String get exerciseDisclaimer =>
      'Consult your doctor before doing this exercise. Stop if you feel pain.';

  @override
  String get prefProgressSub =>
      'View your exercise history and recovery milestones';

  @override
  String get prefPrescribed => 'Prescribed Exercises';

  @override
  String get prefPrescribedSub => 'Exercises prescribed by your doctor';

  @override
  String get prefWorkoutGoals => 'Workout Goals';

  @override
  String get prefWorkoutGoalsSub => 'Set and manage your rehabilitation goals';

  @override
  String get prefIntensity => 'Intensity';

  @override
  String get prefIntensitySub => 'Adjust exercise difficulty level';

  @override
  String get prefDoctorNotesSub => 'Special instructions from your doctor';

  @override
  String get thisWeek => 'This Week';

  @override
  String get summarySessions => 'Sessions';

  @override
  String get summaryMinutes => 'Minutes';

  @override
  String get summaryStreak => 'Streak';

  @override
  String get searchCondition => 'Search a condition...';

  @override
  String get seekUrgentCare => 'Seek urgent care if you have';

  @override
  String get conditionDisclaimer =>
      'General guidance only. Always follow your doctor\'s specific advice for your condition.';

  @override
  String get noMatchingCondition => 'No matching condition.';

  @override
  String get condDo => 'Do';

  @override
  String get condDont => 'Don\'t';

  @override
  String get condSeekHelp => 'Seek help if';

  @override
  String get labResultReady => 'Result Ready Alert';

  @override
  String get labResultReadySub =>
      'Get notified as soon as your lab results are available';

  @override
  String get labTestReminders => 'Test Reminders';

  @override
  String get labTestRemindersSub => 'Remind me before scheduled lab visits';

  @override
  String get labReportSharing => 'Report Sharing';

  @override
  String get labAutoShare => 'Auto-Share with Doctor';

  @override
  String get labAutoShareSub =>
      'Automatically forward new results to your treating doctor';

  @override
  String get labRecords => 'Records';

  @override
  String get labReportHistory => 'Report History';

  @override
  String get labReportHistorySub => 'View and download your past lab reports';

  @override
  String get labPreferredLabs => 'Preferred Labs';

  @override
  String get labPreferredLabsSub => 'Set your favourite diagnostic centres';

  @override
  String get labTestCategories => 'Test Categories';

  @override
  String get labTestCategoriesSub => 'Manage categories you frequently book';

  @override
  String get labActivity => 'Lab Activity';

  @override
  String get labTestsBooked => 'Tests Booked';

  @override
  String get labReportsReady => 'Reports Ready';

  @override
  String get labPending => 'Pending';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusReschedule => 'Reschedule';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusMissed => 'Missed';

  @override
  String get modeLabVisit => 'Lab Visit';

  @override
  String get modeOnlineGroup => 'Online Group';

  @override
  String get modeVideoConsult => 'Video Consult';

  @override
  String get loadingNotifications => 'Loading notifications…';

  @override
  String get notificationsLoadError => 'Couldn\'t load notifications.';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get assessmentsLoadError =>
      'Couldn\'t load assessments. Please try again.';

  @override
  String get noAssessments => 'No assessments yet';

  @override
  String get noAssessmentsBody =>
      'Your doctor will add assessments\nduring or after your consultation.';

  @override
  String get latestFollowUp => 'Latest Follow-up Assessment';

  @override
  String get tapToViewDetails => 'Tap to view details';

  @override
  String get downloadAsPdf => 'Download as PDF';

  @override
  String get pdfGenerateFailed => 'Could not generate PDF. Please try again.';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get creatingProfile => 'Creating your profile...';

  @override
  String get profileSaveFailed => 'Couldn\'t save profile. Please try again.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get cameraGalleryError =>
      'Couldn\'t open camera/gallery. Please try again.';

  @override
  String get selectGender => 'Please select your gender';

  @override
  String get ppFirstName => 'First Name';

  @override
  String get ppMiddleName => 'Middle Name';

  @override
  String get ppLastName => 'Last Name';

  @override
  String get dobFormat => 'DD/MM/YYYY';

  @override
  String get contactInfo => 'Contact Information';

  @override
  String get ppAddressLine1Hint => 'House / Flat / Street';

  @override
  String get ppAddressLine2 => 'Address Line 2';

  @override
  String get ppAddressLine2Hint => 'Area / Locality (optional)';

  @override
  String get pincodeInvalid => 'Enter a valid 6-digit pincode';

  @override
  String get ppCitySearch => 'Search city...';

  @override
  String get medicalBackground => 'Medical Background';

  @override
  String get medicalBackgroundSub =>
      'This helps your doctor give you better care.';

  @override
  String get bmiAutoCalc => 'BMI (auto-calculated)';

  @override
  String get bmiHint => 'Enter height & weight above';

  @override
  String bmiCategoryLabel(Object category) {
    return 'Category: $category';
  }

  @override
  String get bmiHealthyWeight => 'Healthy Weight';

  @override
  String get bmiObese1 => 'Obese Class 1';

  @override
  String get bmiObese2 => 'Obese Class 2';

  @override
  String get bmiObese3 => 'Obese Class 3';

  @override
  String get currentMedication => 'Current Medication (optional)';

  @override
  String get currentMedicationHint => 'e.g. Metformin 500mg';

  @override
  String get pastSurgeries => 'Past Surgeries (optional)';

  @override
  String get pastSurgeriesHint => 'e.g. Appendectomy 2019';

  @override
  String get completeProfile => 'Complete Profile';

  @override
  String get sexTitle => 'Sex';

  @override
  String get developedBy => 'Developed By Therayu Team';

  @override
  String get aboutAppBody =>
      'Therayu is your all-in-one physiotherapy companion — built to simplify online consultations, session tracking, and recovery monitoring for both doctors and patients.';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutLastUpdate => 'Last Update';

  @override
  String copyright(Object year) {
    return '© $year Therayu. All rights reserved.';
  }

  @override
  String get fbYogaRating => 'Yoga rating';

  @override
  String get fbYogaRatingSub => 'Share your experience with Yoga instructor';

  @override
  String get emojiWorst => 'Worst';

  @override
  String get emojiNotGood => 'Not Good';

  @override
  String get emojiFine => 'Fine';

  @override
  String get emojiLookGood => 'Look Good';

  @override
  String get emojiVeryGood => 'Very Good';

  @override
  String get fbAdditional => 'Additional feedback';

  @override
  String get fbCommentsHint => 'Add your comments...';

  @override
  String get fbAppRating => 'App rating';

  @override
  String get fbServiceRating => 'Your service rating';

  @override
  String get fbSubmit => 'Submit feedback';

  @override
  String get msgNeedAppointment =>
      'You need an appointment before you can message a doctor. Book one first, then message them here.';

  @override
  String get msgOpenError => 'Couldn\'t open your messages. Please try again.';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get tabFaqs => 'FAQs';

  @override
  String get tabContactUs => 'Contact Us';

  @override
  String get faq1Q => 'How do I start a video consultation?';

  @override
  String get faq1A =>
      'Tap the Start Call button on your upcoming appointment card.';

  @override
  String get faq2Q => 'Can I reschedule or cancel an appointment?';

  @override
  String get faq2A =>
      'Yes, you can reschedule or cancel from the appointment screen.';

  @override
  String get faq3Q => 'What should I do if my doctor doesn\'t join?';

  @override
  String get faq3A => 'Please wait for a few minutes or contact support.';

  @override
  String get faq4Q => 'How do I view my appointment details?';

  @override
  String get faq4A =>
      'Your appointment details are available on the schedule page.';

  @override
  String get faq5Q => 'Is my video consultation secure?';

  @override
  String get faq5A => 'Yes, all consultations are encrypted and secure.';

  @override
  String get contactCustomerService => 'Customer Service';

  @override
  String get contactCustomerServiceInfo =>
      'Our support team is available 9 AM – 6 PM.';

  @override
  String get contactWebsite => 'Website';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get noTransactionsBody => 'Your payment history will appear here.';

  @override
  String get receipt => 'Receipt';

  @override
  String get invDescription => 'Description';

  @override
  String get invStatus => 'Status';

  @override
  String get invCategory => 'Category';

  @override
  String get invMethod => 'Method';

  @override
  String get invPaidTo => 'Paid to';

  @override
  String get invReference => 'Reference';

  @override
  String get copyReceipt => 'Copy receipt';

  @override
  String get receiptCopied => 'Receipt copied to clipboard';

  @override
  String get docLoadAppointmentsError => 'Could not load your appointments.';

  @override
  String get docBookFirst => 'Book a doctor first to share documents.';

  @override
  String get docShareWith => 'Share with';

  @override
  String get docShared => 'Document shared with doctor';

  @override
  String get docShareError => 'Could not share document.';

  @override
  String get docUploaded => 'Document uploaded to doctor';

  @override
  String get docUploadError => 'Could not upload.';

  @override
  String get docWhatFor => 'What is this document for?';

  @override
  String get docNoteHint => 'e.g. Old MRI report, blood test, X-ray';

  @override
  String get docShare => 'Share';

  @override
  String get docOpenError => 'Could not open document.';

  @override
  String get docsLoadError => 'Could not load documents.';

  @override
  String get noDocuments => 'No documents yet';

  @override
  String get docRequested => 'Document requested';

  @override
  String get docRequestedSub => 'Requested by doctor • tap to upload';

  @override
  String get docUpload => 'Upload';

  @override
  String get docSharedByYou => 'Shared by you';

  @override
  String get docSharedByDoctor => 'Shared by doctor';
}
