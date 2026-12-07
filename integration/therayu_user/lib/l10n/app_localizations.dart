import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Therayu'**
  String get appTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @languageMarathi.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get languageMarathi;

  /// No description provided for @languageNativeEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNativeEnglish;

  /// No description provided for @languageNativeHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get languageNativeHindi;

  /// No description provided for @languageNativeMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी'**
  String get languageNativeMarathi;

  /// No description provided for @languageApplied.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageApplied;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get actionSeeAll;

  /// No description provided for @actionBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get actionBook;

  /// No description provided for @actionDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get actionDownload;

  /// No description provided for @actionViewDocument.
  ///
  /// In en, this message translates to:
  /// **'View Document'**
  String get actionViewDocument;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get navYoga;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navConsult.
  ///
  /// In en, this message translates to:
  /// **'Consult'**
  String get navConsult;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeOurServices.
  ///
  /// In en, this message translates to:
  /// **'Our Services'**
  String get homeOurServices;

  /// No description provided for @homeUpcomingAppointments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Appointments'**
  String get homeUpcomingAppointments;

  /// No description provided for @servicePhysiotherapy.
  ///
  /// In en, this message translates to:
  /// **'Physiotherapy'**
  String get servicePhysiotherapy;

  /// No description provided for @serviceAyurvedic.
  ///
  /// In en, this message translates to:
  /// **'Ayurvedic'**
  String get serviceAyurvedic;

  /// No description provided for @serviceExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get serviceExercise;

  /// No description provided for @serviceMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get serviceMedicine;

  /// No description provided for @serviceAssessments.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get serviceAssessments;

  /// No description provided for @serviceLabTests.
  ///
  /// In en, this message translates to:
  /// **'Lab Tests'**
  String get serviceLabTests;

  /// No description provided for @serviceDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get serviceDocuments;

  /// No description provided for @serviceYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get serviceYoga;

  /// No description provided for @serviceLabReports.
  ///
  /// In en, this message translates to:
  /// **'Lab Reports'**
  String get serviceLabReports;

  /// No description provided for @comingSoonYogaBody.
  ///
  /// In en, this message translates to:
  /// **'Yoga sessions are on their way.\nStay tuned for updates!'**
  String get comingSoonYogaBody;

  /// No description provided for @comingSoonLabBody.
  ///
  /// In en, this message translates to:
  /// **'Lab test booking is on its way.\nStay tuned for updates!'**
  String get comingSoonLabBody;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Reports'**
  String get reportsTitle;

  /// No description provided for @reportsDiagnostic.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic Reports'**
  String get reportsDiagnostic;

  /// No description provided for @reportsClinical.
  ///
  /// In en, this message translates to:
  /// **'Clinical Tests'**
  String get reportsClinical;

  /// No description provided for @reportsNone.
  ///
  /// In en, this message translates to:
  /// **'No reports available'**
  String get reportsNone;

  /// No description provided for @reportDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get reportDownloading;

  /// No description provided for @reportSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your device.'**
  String get reportSaved;

  /// No description provided for @reportDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download. Try again.'**
  String get reportDownloadFailed;

  /// No description provided for @reportsDownloadSummary.
  ///
  /// In en, this message translates to:
  /// **'Download Reports Summary'**
  String get reportsDownloadSummary;

  /// No description provided for @reportFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get reportFieldType;

  /// No description provided for @reportFieldReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported By'**
  String get reportFieldReportedBy;

  /// No description provided for @reportFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reportFieldDate;

  /// No description provided for @reportFieldFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get reportFieldFile;

  /// No description provided for @scheduleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load schedule'**
  String get scheduleLoadError;

  /// No description provided for @scheduleConnectionRetry.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again.'**
  String get scheduleConnectionRetry;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get actionTryAgain;

  /// No description provided for @schedulePickDate.
  ///
  /// In en, this message translates to:
  /// **'Tap the calendar to pick a date'**
  String get schedulePickDate;

  /// No description provided for @scheduleShowingPrefix.
  ///
  /// In en, this message translates to:
  /// **'Showing'**
  String get scheduleShowingPrefix;

  /// No description provided for @scheduleClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get scheduleClear;

  /// No description provided for @scheduleNoPast.
  ///
  /// In en, this message translates to:
  /// **'No past appointments'**
  String get scheduleNoPast;

  /// No description provided for @scheduleNoPastBody.
  ///
  /// In en, this message translates to:
  /// **'Your appointment history will appear here.'**
  String get scheduleNoPastBody;

  /// No description provided for @tabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tabAll;

  /// No description provided for @tabLabScans.
  ///
  /// In en, this message translates to:
  /// **'Lab & Scans'**
  String get tabLabScans;

  /// No description provided for @tabDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get tabDoctor;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @scheduleNoAppointments.
  ///
  /// In en, this message translates to:
  /// **'No Appointments Yet'**
  String get scheduleNoAppointments;

  /// No description provided for @scheduleNoAppointmentsBody.
  ///
  /// In en, this message translates to:
  /// **'Your upcoming appointments will appear here.\nBook a session to get started.'**
  String get scheduleNoAppointmentsBody;

  /// No description provided for @findDoctors.
  ///
  /// In en, this message translates to:
  /// **'Find Doctors'**
  String get findDoctors;

  /// No description provided for @chatWithDoctor.
  ///
  /// In en, this message translates to:
  /// **'Chat with Doctor'**
  String get chatWithDoctor;

  /// No description provided for @viewConsultationDetails.
  ///
  /// In en, this message translates to:
  /// **'View Consultation Details'**
  String get viewConsultationDetails;

  /// No description provided for @actionRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get actionRate;

  /// No description provided for @actionChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get actionChat;

  /// No description provided for @joinCall.
  ///
  /// In en, this message translates to:
  /// **'Join Call'**
  String get joinCall;

  /// No description provided for @actionReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get actionReschedule;

  /// No description provided for @rateAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your appointment'**
  String get rateAppointmentTitle;

  /// No description provided for @rateSessionQuestion.
  ///
  /// In en, this message translates to:
  /// **'How was your session with {name}?'**
  String rateSessionQuestion(Object name);

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Leave a comment (optional)'**
  String get commentOptional;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// No description provided for @reviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Review submitted. Thank you!'**
  String get reviewSubmitted;

  /// No description provided for @reviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit review. Try again.'**
  String get reviewFailed;

  /// No description provided for @chatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Chat is not available for this appointment'**
  String get chatUnavailable;

  /// No description provided for @callNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Call has not been started by the doctor yet'**
  String get callNotStarted;

  /// No description provided for @bookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get bookingTitle;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @confirmingInPerson.
  ///
  /// In en, this message translates to:
  /// **'Confirming your in-person appointment…'**
  String get confirmingInPerson;

  /// No description provided for @bookingSummary.
  ///
  /// In en, this message translates to:
  /// **'Booking Summary'**
  String get bookingSummary;

  /// No description provided for @summaryTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get summaryTime;

  /// No description provided for @summaryMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get summaryMode;

  /// No description provided for @modeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get modeOnline;

  /// No description provided for @modeInPerson.
  ///
  /// In en, this message translates to:
  /// **'In-Person'**
  String get modeInPerson;

  /// No description provided for @consultationFee.
  ///
  /// In en, this message translates to:
  /// **'Consultation Fee'**
  String get consultationFee;

  /// No description provided for @taxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax (7.5%)'**
  String get taxLabel;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @securePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure Payment'**
  String get securePayment;

  /// No description provided for @securePaymentBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll choose Card, UPI, or Wallet on the next secure screen.'**
  String get securePaymentBody;

  /// No description provided for @proceedToPay.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Pay ₹{amount}'**
  String proceedToPay(Object amount);

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBooking;

  /// No description provided for @doctorNamed.
  ///
  /// In en, this message translates to:
  /// **'Dr. {name}'**
  String doctorNamed(Object name);

  /// No description provided for @weeklyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Make this a weekly plan?'**
  String get weeklyPlanTitle;

  /// No description provided for @weeklyPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Book the same day & time for the next few weeks. You pay for each session as you attend it — nothing extra is charged now.'**
  String get weeklyPlanBody;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get noThanks;

  /// No description provided for @weeksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks'**
  String weeksCount(Object count);

  /// No description provided for @bookedMoreSessions.
  ///
  /// In en, this message translates to:
  /// **'Booked {count} more weekly sessions.'**
  String bookedMoreSessions(Object count);

  /// No description provided for @bookedSomeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Booked {booked} of {total} — some slots were unavailable.'**
  String bookedSomeUnavailable(Object booked, Object total);

  /// No description provided for @bookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete your booking. Please try again.'**
  String get bookingFailed;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed. Please try again.'**
  String get paymentFailed;

  /// No description provided for @paymentReceivedBookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment received but booking failed. Please contact support.'**
  String get paymentReceivedBookingFailed;

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmed!'**
  String get bookingConfirmed;

  /// No description provided for @bookingConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'Your appointment with Dr. {name} has been booked successfully.'**
  String bookingConfirmedBody(Object name);

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @physioAyurvedaTitle.
  ///
  /// In en, this message translates to:
  /// **'Physio and Ayurveda'**
  String get physioAyurvedaTitle;

  /// No description provided for @findADoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get findADoctor;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get tabTreatment;

  /// No description provided for @catOrthopedic.
  ///
  /// In en, this message translates to:
  /// **'Orthopedic'**
  String get catOrthopedic;

  /// No description provided for @catNeurological.
  ///
  /// In en, this message translates to:
  /// **'Neurological'**
  String get catNeurological;

  /// No description provided for @catPediatric.
  ///
  /// In en, this message translates to:
  /// **'Pediatric'**
  String get catPediatric;

  /// No description provided for @catSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get catSports;

  /// No description provided for @catAyurveda.
  ///
  /// In en, this message translates to:
  /// **'Ayurveda'**
  String get catAyurveda;

  /// No description provided for @catPanchkarma.
  ///
  /// In en, this message translates to:
  /// **'Panchkarma'**
  String get catPanchkarma;

  /// No description provided for @catShalakyatantra.
  ///
  /// In en, this message translates to:
  /// **'Shalakyatantra'**
  String get catShalakyatantra;

  /// No description provided for @catBalroga.
  ///
  /// In en, this message translates to:
  /// **'Balroga'**
  String get catBalroga;

  /// No description provided for @catStriroga.
  ///
  /// In en, this message translates to:
  /// **'Striroga'**
  String get catStriroga;

  /// No description provided for @catManasikRog.
  ///
  /// In en, this message translates to:
  /// **'Manasik rog'**
  String get catManasikRog;

  /// No description provided for @topDoctors.
  ///
  /// In en, this message translates to:
  /// **'Top Doctors'**
  String get topDoctors;

  /// No description provided for @doctorsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load doctors. Please try again.'**
  String get doctorsLoadFailed;

  /// No description provided for @noTopDoctors.
  ///
  /// In en, this message translates to:
  /// **'No top doctors available yet.'**
  String get noTopDoctors;

  /// No description provided for @yearsExpShort.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs exp'**
  String yearsExpShort(Object years);

  /// No description provided for @findADoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a Doctor'**
  String get findADoctorTitle;

  /// No description provided for @searchDoctorsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, specialty or city'**
  String get searchDoctorsHint;

  /// No description provided for @findingDoctors.
  ///
  /// In en, this message translates to:
  /// **'Finding doctors for you…'**
  String get findingDoctors;

  /// No description provided for @doctorsLoadConnFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load doctors. Please check your connection.'**
  String get doctorsLoadConnFailed;

  /// No description provided for @noDoctorsFound.
  ///
  /// In en, this message translates to:
  /// **'No doctors found'**
  String get noDoctorsFound;

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for {label}. Try a different name or specialty.'**
  String noResultsFor(Object label);

  /// No description provided for @recentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently Viewed'**
  String get recentlyViewed;

  /// No description provided for @allDoctors.
  ///
  /// In en, this message translates to:
  /// **'All Doctors'**
  String get allDoctors;

  /// No description provided for @perVisit.
  ///
  /// In en, this message translates to:
  /// **'per visit'**
  String get perVisit;

  /// No description provided for @doctorDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor Details'**
  String get doctorDetailsTitle;

  /// No description provided for @doctorDetailsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load doctor details.'**
  String get doctorDetailsLoadFailed;

  /// No description provided for @feeOnlineClinic.
  ///
  /// In en, this message translates to:
  /// **'₹{online} online · ₹{clinic} clinic'**
  String feeOnlineClinic(Object online, Object clinic);

  /// No description provided for @consultationAmount.
  ///
  /// In en, this message translates to:
  /// **'Consultation: ₹{amount}'**
  String consultationAmount(Object amount);

  /// No description provided for @consultationFeeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Consultation fee not set'**
  String get consultationFeeNotSet;

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get errorLoadingData;

  /// No description provided for @tabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tabDetails;

  /// No description provided for @tabAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get tabAvailability;

  /// No description provided for @tabReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get tabReview;

  /// No description provided for @cantFindSlot.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find a slot? '**
  String get cantFindSlot;

  /// No description provided for @joinWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get joinWaitlist;

  /// No description provided for @waitlistJoined.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waitlist. We\'ll notify you when a slot opens.'**
  String get waitlistJoined;

  /// No description provided for @waitlistFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join the waitlist. Try again.'**
  String get waitlistFailed;

  /// No description provided for @loadingAvailability.
  ///
  /// In en, this message translates to:
  /// **'Loading availability…'**
  String get loadingAvailability;

  /// No description provided for @availabilityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load availability.'**
  String get availabilityLoadFailed;

  /// No description provided for @doctorNotAvailableDay.
  ///
  /// In en, this message translates to:
  /// **'Doctor is not available on this day'**
  String get doctorNotAvailableDay;

  /// No description provided for @availableOnDays.
  ///
  /// In en, this message translates to:
  /// **'Available on: {days}'**
  String availableOnDays(Object days);

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Please complete your profile before booking an appointment.'**
  String get completeProfileBody;

  /// No description provided for @actionLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get actionLater;

  /// No description provided for @completeNow.
  ///
  /// In en, this message translates to:
  /// **'Complete now'**
  String get completeNow;

  /// No description provided for @noModeSlots.
  ///
  /// In en, this message translates to:
  /// **'No {mode} slots available\nfor this day'**
  String noModeSlots(Object mode);

  /// No description provided for @selectDayTime.
  ///
  /// In en, this message translates to:
  /// **'Select Day and Time'**
  String get selectDayTime;

  /// No description provided for @legendAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get legendAvailable;

  /// No description provided for @legendBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get legendBooked;

  /// No description provided for @legendSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get legendSoon;

  /// No description provided for @selectedSlot.
  ///
  /// In en, this message translates to:
  /// **'Selected: {time}'**
  String selectedSlot(Object time);

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book Appointment'**
  String get bookAppointment;

  /// No description provided for @doctorInfoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Doctor information is not available.'**
  String get doctorInfoUnavailable;

  /// No description provided for @statPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get statPatients;

  /// No description provided for @statYears.
  ///
  /// In en, this message translates to:
  /// **'{years} Years'**
  String statYears(Object years);

  /// No description provided for @statExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get statExperience;

  /// No description provided for @statRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get statRating;

  /// No description provided for @ratingNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get ratingNew;

  /// No description provided for @licensingRegistration.
  ///
  /// In en, this message translates to:
  /// **'Licensing / Registration'**
  String get licensingRegistration;

  /// No description provided for @licenseQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get licenseQualification;

  /// No description provided for @licenseNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'License No.'**
  String get licenseNumberLabel;

  /// No description provided for @licenseIssuedBy.
  ///
  /// In en, this message translates to:
  /// **'Issued by'**
  String get licenseIssuedBy;

  /// No description provided for @licenseIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue Date'**
  String get licenseIssueDate;

  /// No description provided for @aboutDoctor.
  ///
  /// In en, this message translates to:
  /// **'About Doctor'**
  String get aboutDoctor;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your profile. Please try again.'**
  String get profileLoadFailed;

  /// No description provided for @labelHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get labelHeight;

  /// No description provided for @labelWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get labelWeight;

  /// No description provided for @labelAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get labelAge;

  /// No description provided for @labelBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get labelBmi;

  /// No description provided for @bmiWithCategory.
  ///
  /// In en, this message translates to:
  /// **'BMI · {category}'**
  String bmiWithCategory(Object category);

  /// No description provided for @ageYrs.
  ///
  /// In en, this message translates to:
  /// **'{age} yrs'**
  String ageYrs(Object age);

  /// No description provided for @bmiUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmiUnderweight;

  /// No description provided for @bmiHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get bmiHealthy;

  /// No description provided for @bmiOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmiOverweight;

  /// No description provided for @bmiObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmiObese;

  /// No description provided for @tabPersonalProfile.
  ///
  /// In en, this message translates to:
  /// **'Personal Profile'**
  String get tabPersonalProfile;

  /// No description provided for @tabDoctorDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Doctor Diagnosis'**
  String get tabDoctorDiagnosis;

  /// No description provided for @tabTreatmentPlan.
  ///
  /// In en, this message translates to:
  /// **'Treatment Plan'**
  String get tabTreatmentPlan;

  /// No description provided for @tabProgressUpdate.
  ///
  /// In en, this message translates to:
  /// **'Progress Update'**
  String get tabProgressUpdate;

  /// No description provided for @noUserData.
  ///
  /// In en, this message translates to:
  /// **'No User Data!'**
  String get noUserData;

  /// No description provided for @statVisitsDone.
  ///
  /// In en, this message translates to:
  /// **'Visits Done'**
  String get statVisitsDone;

  /// No description provided for @statLastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last Visit'**
  String get statLastVisit;

  /// No description provided for @statHealthRating.
  ///
  /// In en, this message translates to:
  /// **'Health Rating'**
  String get statHealthRating;

  /// No description provided for @healthSummary.
  ///
  /// In en, this message translates to:
  /// **'Health Summary'**
  String get healthSummary;

  /// No description provided for @summaryIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get summaryIssue;

  /// No description provided for @summaryAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get summaryAllergies;

  /// No description provided for @summaryMedications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get summaryMedications;

  /// No description provided for @summaryLifeStyle.
  ///
  /// In en, this message translates to:
  /// **'Life Style'**
  String get summaryLifeStyle;

  /// No description provided for @summarySleepDuration.
  ///
  /// In en, this message translates to:
  /// **'Sleep Duration'**
  String get summarySleepDuration;

  /// No description provided for @sleepHours.
  ///
  /// In en, this message translates to:
  /// **'{min} - {max} hrs'**
  String sleepHours(Object min, Object max);

  /// No description provided for @noHealthSummary.
  ///
  /// In en, this message translates to:
  /// **'No health summary recorded yet'**
  String get noHealthSummary;

  /// No description provided for @previousReports.
  ///
  /// In en, this message translates to:
  /// **'Previous Reports'**
  String get previousReports;

  /// No description provided for @noReportsUploaded.
  ///
  /// In en, this message translates to:
  /// **'No reports uploaded yet'**
  String get noReportsUploaded;

  /// No description provided for @labelReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get labelReport;

  /// No description provided for @viewAssessment.
  ///
  /// In en, this message translates to:
  /// **'View Assessment'**
  String get viewAssessment;

  /// No description provided for @diagNoTitle.
  ///
  /// In en, this message translates to:
  /// **'No diagnosis yet'**
  String get diagNoTitle;

  /// No description provided for @diagNoBody.
  ///
  /// In en, this message translates to:
  /// **'Your doctor\'s diagnosis will appear here after your first consultation.'**
  String get diagNoBody;

  /// No description provided for @downloadConsultationSummary.
  ///
  /// In en, this message translates to:
  /// **'Download Consultation Summary'**
  String get downloadConsultationSummary;

  /// No description provided for @downloadPrescription.
  ///
  /// In en, this message translates to:
  /// **'Download Prescription (Rx)'**
  String get downloadPrescription;

  /// No description provided for @diagnosisSummary.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis Summary'**
  String get diagnosisSummary;

  /// No description provided for @diagCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get diagCondition;

  /// No description provided for @diagAffectedArea.
  ///
  /// In en, this message translates to:
  /// **'Affected Area'**
  String get diagAffectedArea;

  /// No description provided for @diagSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get diagSeverity;

  /// No description provided for @labelDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get labelDuration;

  /// No description provided for @durationMonths.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String durationMonths(Object count);

  /// No description provided for @diagProbableCause.
  ///
  /// In en, this message translates to:
  /// **'Probable Cause'**
  String get diagProbableCause;

  /// No description provided for @prescribedMedicines.
  ///
  /// In en, this message translates to:
  /// **'Prescribed Medicines'**
  String get prescribedMedicines;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String daysCount(Object count);

  /// No description provided for @tpNoTitle.
  ///
  /// In en, this message translates to:
  /// **'No treatment plan yet'**
  String get tpNoTitle;

  /// No description provided for @tpNoBody.
  ///
  /// In en, this message translates to:
  /// **'Your personalised treatment plan will appear here once your doctor creates one.'**
  String get tpNoBody;

  /// No description provided for @tpConsultingDoctor.
  ///
  /// In en, this message translates to:
  /// **'Consulting Doctor'**
  String get tpConsultingDoctor;

  /// No description provided for @tpPhysiotherapist.
  ///
  /// In en, this message translates to:
  /// **'Physiotherapist'**
  String get tpPhysiotherapist;

  /// No description provided for @daysLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Days'**
  String daysLabel(Object count);

  /// No description provided for @tpFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get tpFrequency;

  /// No description provided for @sessionsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions/week'**
  String sessionsPerWeek(Object count);

  /// No description provided for @treatmentSessions.
  ///
  /// In en, this message translates to:
  /// **'Treatment Sessions'**
  String get treatmentSessions;

  /// No description provided for @weekN.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String weekN(Object n);

  /// No description provided for @tpFocusArea.
  ///
  /// In en, this message translates to:
  /// **'Focus Area'**
  String get tpFocusArea;

  /// No description provided for @tpKeyExercises.
  ///
  /// In en, this message translates to:
  /// **'Key Exercises'**
  String get tpKeyExercises;

  /// No description provided for @minsPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count} mins/day'**
  String minsPerDay(Object count);

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgress;

  /// No description provided for @percentMovement.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Movement'**
  String percentMovement(Object percent);

  /// No description provided for @exerciseAllotted.
  ///
  /// In en, this message translates to:
  /// **'Exercise Allotted'**
  String get exerciseAllotted;

  /// No description provided for @minShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minShort(Object count);

  /// No description provided for @repsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Reps'**
  String repsCount(Object count);

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get markDone;

  /// No description provided for @markNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark not done'**
  String get markNotDone;

  /// No description provided for @meditationsAllotted.
  ///
  /// In en, this message translates to:
  /// **'Meditations Allotted'**
  String get meditationsAllotted;

  /// No description provided for @tpReviewDate.
  ///
  /// In en, this message translates to:
  /// **'Review Date'**
  String get tpReviewDate;

  /// No description provided for @tpTip.
  ///
  /// In en, this message translates to:
  /// **'TIP'**
  String get tpTip;

  /// No description provided for @painLevelChart.
  ///
  /// In en, this message translates to:
  /// **'Pain Level Chart'**
  String get painLevelChart;

  /// No description provided for @progressTracking.
  ///
  /// In en, this message translates to:
  /// **'Progress Tracking'**
  String get progressTracking;

  /// No description provided for @progExerciseDone.
  ///
  /// In en, this message translates to:
  /// **'Exercise Done'**
  String get progExerciseDone;

  /// No description provided for @overallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall Progress'**
  String get overallProgress;

  /// No description provided for @painReduced.
  ///
  /// In en, this message translates to:
  /// **'Pain Reduced'**
  String get painReduced;

  /// No description provided for @mobilityImproved.
  ///
  /// In en, this message translates to:
  /// **'Mobility Improved'**
  String get mobilityImproved;

  /// No description provided for @forwardBend.
  ///
  /// In en, this message translates to:
  /// **'Forward Bend'**
  String get forwardBend;

  /// No description provided for @backwardBend.
  ///
  /// In en, this message translates to:
  /// **'Backward Bend'**
  String get backwardBend;

  /// No description provided for @currentProgress.
  ///
  /// In en, this message translates to:
  /// **'Current Progress'**
  String get currentProgress;

  /// No description provided for @painLevel.
  ///
  /// In en, this message translates to:
  /// **'Pain Level'**
  String get painLevel;

  /// No description provided for @mobility.
  ///
  /// In en, this message translates to:
  /// **'Mobility'**
  String get mobility;

  /// No description provided for @xOfTen.
  ///
  /// In en, this message translates to:
  /// **'{value} of 10'**
  String xOfTen(Object value);

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get lastWeek;

  /// No description provided for @previousVisit.
  ///
  /// In en, this message translates to:
  /// **'(Previous visit)'**
  String get previousVisit;

  /// No description provided for @progProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progProgress;

  /// No description provided for @functionActivity.
  ///
  /// In en, this message translates to:
  /// **'Function Activity'**
  String get functionActivity;

  /// No description provided for @focus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focus;

  /// No description provided for @improvement.
  ///
  /// In en, this message translates to:
  /// **'Improvement'**
  String get improvement;

  /// No description provided for @logTodaysProgress.
  ///
  /// In en, this message translates to:
  /// **'Log Today\'s Progress'**
  String get logTodaysProgress;

  /// No description provided for @painLevelValue.
  ///
  /// In en, this message translates to:
  /// **'Pain Level: {value} / 10'**
  String painLevelValue(Object value);

  /// No description provided for @selectMobility.
  ///
  /// In en, this message translates to:
  /// **'Select mobility'**
  String get selectMobility;

  /// No description provided for @mobFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get mobFull;

  /// No description provided for @mobGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get mobGood;

  /// No description provided for @mobModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get mobModerate;

  /// No description provided for @mobLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get mobLimited;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @actionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get actionSubmit;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Your care, your schedule'**
  String get authTagline;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back to Therayu'**
  String get loginWelcomeBack;

  /// No description provided for @signupWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Therayu'**
  String get signupWelcome;

  /// No description provided for @authEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number to continue as a patient'**
  String get authEnterPhone;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sending;

  /// No description provided for @getOtp.
  ///
  /// In en, this message translates to:
  /// **'Get OTP'**
  String get getOtp;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @signInBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Biometrics'**
  String get signInBiometrics;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @signupAction.
  ///
  /// In en, this message translates to:
  /// **'Signup'**
  String get signupAction;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @loginAction.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginAction;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google Sign In'**
  String get googleSignIn;

  /// No description provided for @appleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Apple Sign In'**
  String get appleSignIn;

  /// No description provided for @socialSignInBody.
  ///
  /// In en, this message translates to:
  /// **'This option needs extra setup. Please use your mobile number to continue for now.'**
  String get socialSignInBody;

  /// No description provided for @verifyOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a 6-digit code to +91 XXXXX {last5}'**
  String otpSentTo(Object last5);

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @verifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyAction;

  /// No description provided for @verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get verifying;

  /// No description provided for @resendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in {seconds}s'**
  String resendOtpIn(Object seconds);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @enterValidOtp.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid OTP'**
  String get enterValidOtp;

  /// No description provided for @onboardSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardSkip;

  /// No description provided for @onboard1Title.
  ///
  /// In en, this message translates to:
  /// **'Holistic Care for Bones & Muscles'**
  String get onboard1Title;

  /// No description provided for @onboard1Lead.
  ///
  /// In en, this message translates to:
  /// **'A unique blend of modern science and ancient wisdom.'**
  String get onboard1Lead;

  /// No description provided for @onboard1Body.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Therayu. We bridge the gap between clinical physiotherapy, restorative Yoga, and healing Ayurveda to relieve pain, reduce stiffness, and rebuild your structural strength from the inside out.'**
  String get onboard1Body;

  /// No description provided for @onboard2Title.
  ///
  /// In en, this message translates to:
  /// **'Your Smart AI Movement Coach'**
  String get onboard2Title;

  /// No description provided for @onboard2Lead.
  ///
  /// In en, this message translates to:
  /// **'Real-time form correction right through your screen.'**
  String get onboard2Lead;

  /// No description provided for @onboard2Body.
  ///
  /// In en, this message translates to:
  /// **'No more guessing games. Our advanced AI camera system tracks your exercises and yoga poses as you perform them, instantly correcting your alignment to ensure complete safety and injury prevention.'**
  String get onboard2Body;

  /// No description provided for @onboard3Title.
  ///
  /// In en, this message translates to:
  /// **'Track Your Transformation'**
  String get onboard3Title;

  /// No description provided for @onboard3Lead.
  ///
  /// In en, this message translates to:
  /// **'Watch your flexibility, strength, and mobility return.'**
  String get onboard3Lead;

  /// No description provided for @onboard3Body.
  ///
  /// In en, this message translates to:
  /// **'Stay motivated with clear, intuitive progress tracking. Celebrate every milestone as your pain levels drop, your range of motion increases, and your body gets stronger every single day.'**
  String get onboard3Body;

  /// No description provided for @mobileHint.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get mobileHint;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a phone number.'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get phoneInvalid;

  /// No description provided for @secPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get secPersonalInfo;

  /// No description provided for @secHealthWellness.
  ///
  /// In en, this message translates to:
  /// **'Health & Wellness'**
  String get secHealthWellness;

  /// No description provided for @secLab.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get secLab;

  /// No description provided for @secConsultations.
  ///
  /// In en, this message translates to:
  /// **'Consultations'**
  String get secConsultations;

  /// No description provided for @secPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get secPayments;

  /// No description provided for @secNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get secNotifications;

  /// No description provided for @secSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get secSupport;

  /// No description provided for @secAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get secAccount;

  /// No description provided for @rowEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get rowEditProfile;

  /// No description provided for @rowEditProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Name, email, Address'**
  String get rowEditProfileSub;

  /// No description provided for @rowMedicalHistory.
  ///
  /// In en, this message translates to:
  /// **'Medical History'**
  String get rowMedicalHistory;

  /// No description provided for @rowMedicalHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis, reports & progress'**
  String get rowMedicalHistorySub;

  /// No description provided for @rowDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get rowDocuments;

  /// No description provided for @rowDocumentsSub.
  ///
  /// In en, this message translates to:
  /// **'Files shared with & by your doctors'**
  String get rowDocumentsSub;

  /// No description provided for @rowMyMeditations.
  ///
  /// In en, this message translates to:
  /// **'My Meditations'**
  String get rowMyMeditations;

  /// No description provided for @rowMyMeditationsSub.
  ///
  /// In en, this message translates to:
  /// **'Assigned by your doctor'**
  String get rowMyMeditationsSub;

  /// No description provided for @rowExercisePrefs.
  ///
  /// In en, this message translates to:
  /// **'Exercise Preferences'**
  String get rowExercisePrefs;

  /// No description provided for @rowExercisePrefsSub.
  ///
  /// In en, this message translates to:
  /// **'Workout goals & intensity'**
  String get rowExercisePrefsSub;

  /// No description provided for @rowUnderstandCondition.
  ///
  /// In en, this message translates to:
  /// **'Understand Your Condition'**
  String get rowUnderstandCondition;

  /// No description provided for @rowUnderstandConditionSub.
  ///
  /// In en, this message translates to:
  /// **'Do\'s, don\'ts & when to seek help'**
  String get rowUnderstandConditionSub;

  /// No description provided for @rowMyGoals.
  ///
  /// In en, this message translates to:
  /// **'My Goals'**
  String get rowMyGoals;

  /// No description provided for @rowMyGoalsSub.
  ///
  /// In en, this message translates to:
  /// **'Recovery targets set by your doctor'**
  String get rowMyGoalsSub;

  /// No description provided for @rowProgressPhotos.
  ///
  /// In en, this message translates to:
  /// **'Progress Photos'**
  String get rowProgressPhotos;

  /// No description provided for @rowProgressPhotosSub.
  ///
  /// In en, this message translates to:
  /// **'Track your recovery visually'**
  String get rowProgressPhotosSub;

  /// No description provided for @rowWeeklyCheckin.
  ///
  /// In en, this message translates to:
  /// **'Weekly Check-in'**
  String get rowWeeklyCheckin;

  /// No description provided for @rowWeeklyCheckinSub.
  ///
  /// In en, this message translates to:
  /// **'Report your symptoms to your doctor'**
  String get rowWeeklyCheckinSub;

  /// No description provided for @rowMessageDoctor.
  ///
  /// In en, this message translates to:
  /// **'Message My Doctor'**
  String get rowMessageDoctor;

  /// No description provided for @rowMessageDoctorSub.
  ///
  /// In en, this message translates to:
  /// **'Chat with your doctor between visits'**
  String get rowMessageDoctorSub;

  /// No description provided for @rowTreatmentConsent.
  ///
  /// In en, this message translates to:
  /// **'Treatment Consent'**
  String get rowTreatmentConsent;

  /// No description provided for @rowTreatmentConsentSub.
  ///
  /// In en, this message translates to:
  /// **'Review & sign your consent form'**
  String get rowTreatmentConsentSub;

  /// No description provided for @rowPillReminder.
  ///
  /// In en, this message translates to:
  /// **'Pill Reminder'**
  String get rowPillReminder;

  /// No description provided for @rowPillReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Medicines Reminder'**
  String get rowPillReminderSub;

  /// No description provided for @rowLabPrefs.
  ///
  /// In en, this message translates to:
  /// **'Lab Result Preferences'**
  String get rowLabPrefs;

  /// No description provided for @rowLabPrefsSub.
  ///
  /// In en, this message translates to:
  /// **'Notifications, sharing & report history'**
  String get rowLabPrefsSub;

  /// No description provided for @rowMyAssessments.
  ///
  /// In en, this message translates to:
  /// **'My Assessments'**
  String get rowMyAssessments;

  /// No description provided for @rowMyAssessmentsSub.
  ///
  /// In en, this message translates to:
  /// **'Physiotherapy, Ayurveda & clinical reports'**
  String get rowMyAssessmentsSub;

  /// No description provided for @rowConsultSettings.
  ///
  /// In en, this message translates to:
  /// **'Consultation Settings'**
  String get rowConsultSettings;

  /// No description provided for @rowConsultSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Preferred mode, timing & language'**
  String get rowConsultSettingsSub;

  /// No description provided for @rowPaymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get rowPaymentHistory;

  /// No description provided for @rowPaymentHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Transactions for appointments, yoga & lab'**
  String get rowPaymentHistorySub;

  /// No description provided for @rowHowToUse.
  ///
  /// In en, this message translates to:
  /// **'How to use Therayu'**
  String get rowHowToUse;

  /// No description provided for @rowHowToUseSub.
  ///
  /// In en, this message translates to:
  /// **'A quick guide to every feature'**
  String get rowHowToUseSub;

  /// No description provided for @rowHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get rowHelpSupport;

  /// No description provided for @rowFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get rowFeedback;

  /// No description provided for @rowFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Share your experience'**
  String get rowFeedbackSub;

  /// No description provided for @rowAboutApp.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get rowAboutApp;

  /// No description provided for @rowPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get rowPrivacyPolicy;

  /// No description provided for @rowTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get rowTerms;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @toggleEnableNotif.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get toggleEnableNotif;

  /// No description provided for @toggleEnableNotifSub.
  ///
  /// In en, this message translates to:
  /// **'Receive push notifications'**
  String get toggleEnableNotifSub;

  /// No description provided for @toggleApptReminders.
  ///
  /// In en, this message translates to:
  /// **'Appointment Reminders'**
  String get toggleApptReminders;

  /// No description provided for @toggleApptRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Reminders before upcoming appointments'**
  String get toggleApptRemindersSub;

  /// No description provided for @toggleSessionReminders.
  ///
  /// In en, this message translates to:
  /// **'Session Reminders'**
  String get toggleSessionReminders;

  /// No description provided for @toggleSessionRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Reminders for yoga & exercise sessions'**
  String get toggleSessionRemindersSub;

  /// No description provided for @defaultPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get defaultPatient;

  /// No description provided for @idLabel.
  ///
  /// In en, this message translates to:
  /// **'ID #{id}'**
  String idLabel(Object id);

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @photoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated.'**
  String get photoUpdated;

  /// No description provided for @photoUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update profile photo. Please try again.'**
  String get photoUpdateFailed;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save settings. Please try again.'**
  String get settingsSaveFailed;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Therayu collects and uses your personal and health information solely to provide you with physiotherapy, Ayurveda, and wellness services. Your data is stored securely and is never sold to third parties. You may request deletion of your account and data at any time by contacting support.'**
  String get privacyPolicyBody;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'By using Therayu, you agree to use the platform for lawful health and wellness purposes only. Consultations and recommendations are informational and do not replace professional medical advice. Therayu reserves the right to suspend accounts that violate these terms.'**
  String get termsBody;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirm;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdated;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @epFirstNameReq.
  ///
  /// In en, this message translates to:
  /// **'First Name *'**
  String get epFirstNameReq;

  /// No description provided for @epFirstNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter first name'**
  String get epFirstNameHint;

  /// No description provided for @epLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get epLastName;

  /// No description provided for @epLastNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter last name'**
  String get epLastNameHint;

  /// No description provided for @epDob.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get epDob;

  /// No description provided for @epDobHint.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get epDobHint;

  /// No description provided for @epGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get epGender;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @epBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood Group'**
  String get epBloodGroup;

  /// No description provided for @epBloodGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Select blood group'**
  String get epBloodGroupHint;

  /// No description provided for @epHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get epHealth;

  /// No description provided for @epHeightCm.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get epHeightCm;

  /// No description provided for @epHeightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 170'**
  String get epHeightHint;

  /// No description provided for @epWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get epWeightKg;

  /// No description provided for @epWeightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 65'**
  String get epWeightHint;

  /// No description provided for @epAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get epAddress;

  /// No description provided for @epAddressLine1.
  ///
  /// In en, this message translates to:
  /// **'Address Line 1'**
  String get epAddressLine1;

  /// No description provided for @epAddressLine1Hint.
  ///
  /// In en, this message translates to:
  /// **'Street, building, area'**
  String get epAddressLine1Hint;

  /// No description provided for @epCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get epCity;

  /// No description provided for @epPincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get epPincode;

  /// No description provided for @epPincodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter pincode'**
  String get epPincodeHint;

  /// No description provided for @cityPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to select city'**
  String get cityPickerHint;

  /// No description provided for @citySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search city, district or state'**
  String get citySearchHint;

  /// No description provided for @noCitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No cities found'**
  String get noCitiesFound;

  /// No description provided for @exLibTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercises & Meditation'**
  String get exLibTitle;

  /// No description provided for @tabMyExercises.
  ///
  /// In en, this message translates to:
  /// **'My Exercises'**
  String get tabMyExercises;

  /// No description provided for @exerciseReminderBody.
  ///
  /// In en, this message translates to:
  /// **'You have {count} exercises to do today. Consult your doctor if anything hurts.'**
  String exerciseReminderBody(Object count);

  /// No description provided for @exerciseMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Nice work! Marked done — your doctor will see this.'**
  String get exerciseMarkedDone;

  /// No description provided for @couldntUpdate.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update. Try again.'**
  String get couldntUpdate;

  /// No description provided for @exercisesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your exercises. Pull down to retry.'**
  String get exercisesLoadError;

  /// No description provided for @noExercisesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No exercises assigned yet.\nYour doctor will add them to your treatment plan.'**
  String get noExercisesAssigned;

  /// No description provided for @doctorNote.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s note: {note}'**
  String doctorNote(Object note);

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get doneToday;

  /// No description provided for @markAsDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get markAsDone;

  /// No description provided for @meditationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your meditations. Pull down to retry.'**
  String get meditationsLoadError;

  /// No description provided for @noMeditationsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No meditations assigned yet.\nYour doctor will add them to your treatment plan.'**
  String get noMeditationsAssigned;

  /// No description provided for @avoidIf.
  ///
  /// In en, this message translates to:
  /// **'Avoid if: {text}'**
  String avoidIf(Object text);

  /// No description provided for @exerciseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Exercise not found.'**
  String get exerciseNotFound;

  /// No description provided for @startGuidedSession.
  ///
  /// In en, this message translates to:
  /// **'Start guided session'**
  String get startGuidedSession;

  /// No description provided for @weeksLabel.
  ///
  /// In en, this message translates to:
  /// **'{weeks} weeks'**
  String weeksLabel(Object weeks);

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @howToPerform.
  ///
  /// In en, this message translates to:
  /// **'How to Perform'**
  String get howToPerform;

  /// No description provided for @contraindications.
  ///
  /// In en, this message translates to:
  /// **'Contraindications'**
  String get contraindications;

  /// No description provided for @doctorNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s Notes'**
  String get doctorNotesTitle;

  /// No description provided for @defaultStep.
  ///
  /// In en, this message translates to:
  /// **'Follow the movement as shown, at a slow, controlled pace.'**
  String get defaultStep;

  /// No description provided for @setComplete.
  ///
  /// In en, this message translates to:
  /// **'Set {count} complete — great work!'**
  String setComplete(Object count);

  /// No description provided for @setLabel.
  ///
  /// In en, this message translates to:
  /// **'Set {count}'**
  String setLabel(Object count);

  /// No description provided for @stepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} / {total}'**
  String stepLabel(Object current, Object total);

  /// No description provided for @exerciseDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Consult your doctor before doing this exercise. Stop if you feel pain.'**
  String get exerciseDisclaimer;

  /// No description provided for @prefProgressSub.
  ///
  /// In en, this message translates to:
  /// **'View your exercise history and recovery milestones'**
  String get prefProgressSub;

  /// No description provided for @prefPrescribed.
  ///
  /// In en, this message translates to:
  /// **'Prescribed Exercises'**
  String get prefPrescribed;

  /// No description provided for @prefPrescribedSub.
  ///
  /// In en, this message translates to:
  /// **'Exercises prescribed by your doctor'**
  String get prefPrescribedSub;

  /// No description provided for @prefWorkoutGoals.
  ///
  /// In en, this message translates to:
  /// **'Workout Goals'**
  String get prefWorkoutGoals;

  /// No description provided for @prefWorkoutGoalsSub.
  ///
  /// In en, this message translates to:
  /// **'Set and manage your rehabilitation goals'**
  String get prefWorkoutGoalsSub;

  /// No description provided for @prefIntensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get prefIntensity;

  /// No description provided for @prefIntensitySub.
  ///
  /// In en, this message translates to:
  /// **'Adjust exercise difficulty level'**
  String get prefIntensitySub;

  /// No description provided for @prefDoctorNotesSub.
  ///
  /// In en, this message translates to:
  /// **'Special instructions from your doctor'**
  String get prefDoctorNotesSub;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @summarySessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get summarySessions;

  /// No description provided for @summaryMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get summaryMinutes;

  /// No description provided for @summaryStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get summaryStreak;

  /// No description provided for @searchCondition.
  ///
  /// In en, this message translates to:
  /// **'Search a condition...'**
  String get searchCondition;

  /// No description provided for @seekUrgentCare.
  ///
  /// In en, this message translates to:
  /// **'Seek urgent care if you have'**
  String get seekUrgentCare;

  /// No description provided for @conditionDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'General guidance only. Always follow your doctor\'s specific advice for your condition.'**
  String get conditionDisclaimer;

  /// No description provided for @noMatchingCondition.
  ///
  /// In en, this message translates to:
  /// **'No matching condition.'**
  String get noMatchingCondition;

  /// No description provided for @condDo.
  ///
  /// In en, this message translates to:
  /// **'Do'**
  String get condDo;

  /// No description provided for @condDont.
  ///
  /// In en, this message translates to:
  /// **'Don\'t'**
  String get condDont;

  /// No description provided for @condSeekHelp.
  ///
  /// In en, this message translates to:
  /// **'Seek help if'**
  String get condSeekHelp;

  /// No description provided for @labResultReady.
  ///
  /// In en, this message translates to:
  /// **'Result Ready Alert'**
  String get labResultReady;

  /// No description provided for @labResultReadySub.
  ///
  /// In en, this message translates to:
  /// **'Get notified as soon as your lab results are available'**
  String get labResultReadySub;

  /// No description provided for @labTestReminders.
  ///
  /// In en, this message translates to:
  /// **'Test Reminders'**
  String get labTestReminders;

  /// No description provided for @labTestRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Remind me before scheduled lab visits'**
  String get labTestRemindersSub;

  /// No description provided for @labReportSharing.
  ///
  /// In en, this message translates to:
  /// **'Report Sharing'**
  String get labReportSharing;

  /// No description provided for @labAutoShare.
  ///
  /// In en, this message translates to:
  /// **'Auto-Share with Doctor'**
  String get labAutoShare;

  /// No description provided for @labAutoShareSub.
  ///
  /// In en, this message translates to:
  /// **'Automatically forward new results to your treating doctor'**
  String get labAutoShareSub;

  /// No description provided for @labRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get labRecords;

  /// No description provided for @labReportHistory.
  ///
  /// In en, this message translates to:
  /// **'Report History'**
  String get labReportHistory;

  /// No description provided for @labReportHistorySub.
  ///
  /// In en, this message translates to:
  /// **'View and download your past lab reports'**
  String get labReportHistorySub;

  /// No description provided for @labPreferredLabs.
  ///
  /// In en, this message translates to:
  /// **'Preferred Labs'**
  String get labPreferredLabs;

  /// No description provided for @labPreferredLabsSub.
  ///
  /// In en, this message translates to:
  /// **'Set your favourite diagnostic centres'**
  String get labPreferredLabsSub;

  /// No description provided for @labTestCategories.
  ///
  /// In en, this message translates to:
  /// **'Test Categories'**
  String get labTestCategories;

  /// No description provided for @labTestCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'Manage categories you frequently book'**
  String get labTestCategoriesSub;

  /// No description provided for @labActivity.
  ///
  /// In en, this message translates to:
  /// **'Lab Activity'**
  String get labActivity;

  /// No description provided for @labTestsBooked.
  ///
  /// In en, this message translates to:
  /// **'Tests Booked'**
  String get labTestsBooked;

  /// No description provided for @labReportsReady.
  ///
  /// In en, this message translates to:
  /// **'Reports Ready'**
  String get labReportsReady;

  /// No description provided for @labPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get labPending;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get statusReschedule;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusMissed;

  /// No description provided for @modeLabVisit.
  ///
  /// In en, this message translates to:
  /// **'Lab Visit'**
  String get modeLabVisit;

  /// No description provided for @modeOnlineGroup.
  ///
  /// In en, this message translates to:
  /// **'Online Group'**
  String get modeOnlineGroup;

  /// No description provided for @modeVideoConsult.
  ///
  /// In en, this message translates to:
  /// **'Video Consult'**
  String get modeVideoConsult;

  /// No description provided for @loadingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Loading notifications…'**
  String get loadingNotifications;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications.'**
  String get notificationsLoadError;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @assessmentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load assessments. Please try again.'**
  String get assessmentsLoadError;

  /// No description provided for @noAssessments.
  ///
  /// In en, this message translates to:
  /// **'No assessments yet'**
  String get noAssessments;

  /// No description provided for @noAssessmentsBody.
  ///
  /// In en, this message translates to:
  /// **'Your doctor will add assessments\nduring or after your consultation.'**
  String get noAssessmentsBody;

  /// No description provided for @latestFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Latest Follow-up Assessment'**
  String get latestFollowUp;

  /// No description provided for @tapToViewDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap to view details'**
  String get tapToViewDetails;

  /// No description provided for @downloadAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Download as PDF'**
  String get downloadAsPdf;

  /// No description provided for @pdfGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate PDF. Please try again.'**
  String get pdfGenerateFailed;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @creatingProfile.
  ///
  /// In en, this message translates to:
  /// **'Creating your profile...'**
  String get creatingProfile;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save profile. Please try again.'**
  String get profileSaveFailed;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @cameraGalleryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open camera/gallery. Please try again.'**
  String get cameraGalleryError;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Please select your gender'**
  String get selectGender;

  /// No description provided for @ppFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get ppFirstName;

  /// No description provided for @ppMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Middle Name'**
  String get ppMiddleName;

  /// No description provided for @ppLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get ppLastName;

  /// No description provided for @dobFormat.
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY'**
  String get dobFormat;

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInfo;

  /// No description provided for @ppAddressLine1Hint.
  ///
  /// In en, this message translates to:
  /// **'House / Flat / Street'**
  String get ppAddressLine1Hint;

  /// No description provided for @ppAddressLine2.
  ///
  /// In en, this message translates to:
  /// **'Address Line 2'**
  String get ppAddressLine2;

  /// No description provided for @ppAddressLine2Hint.
  ///
  /// In en, this message translates to:
  /// **'Area / Locality (optional)'**
  String get ppAddressLine2Hint;

  /// No description provided for @pincodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit pincode'**
  String get pincodeInvalid;

  /// No description provided for @ppCitySearch.
  ///
  /// In en, this message translates to:
  /// **'Search city...'**
  String get ppCitySearch;

  /// No description provided for @medicalBackground.
  ///
  /// In en, this message translates to:
  /// **'Medical Background'**
  String get medicalBackground;

  /// No description provided for @medicalBackgroundSub.
  ///
  /// In en, this message translates to:
  /// **'This helps your doctor give you better care.'**
  String get medicalBackgroundSub;

  /// No description provided for @bmiAutoCalc.
  ///
  /// In en, this message translates to:
  /// **'BMI (auto-calculated)'**
  String get bmiAutoCalc;

  /// No description provided for @bmiHint.
  ///
  /// In en, this message translates to:
  /// **'Enter height & weight above'**
  String get bmiHint;

  /// No description provided for @bmiCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String bmiCategoryLabel(Object category);

  /// No description provided for @bmiHealthyWeight.
  ///
  /// In en, this message translates to:
  /// **'Healthy Weight'**
  String get bmiHealthyWeight;

  /// No description provided for @bmiObese1.
  ///
  /// In en, this message translates to:
  /// **'Obese Class 1'**
  String get bmiObese1;

  /// No description provided for @bmiObese2.
  ///
  /// In en, this message translates to:
  /// **'Obese Class 2'**
  String get bmiObese2;

  /// No description provided for @bmiObese3.
  ///
  /// In en, this message translates to:
  /// **'Obese Class 3'**
  String get bmiObese3;

  /// No description provided for @currentMedication.
  ///
  /// In en, this message translates to:
  /// **'Current Medication (optional)'**
  String get currentMedication;

  /// No description provided for @currentMedicationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Metformin 500mg'**
  String get currentMedicationHint;

  /// No description provided for @pastSurgeries.
  ///
  /// In en, this message translates to:
  /// **'Past Surgeries (optional)'**
  String get pastSurgeries;

  /// No description provided for @pastSurgeriesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Appendectomy 2019'**
  String get pastSurgeriesHint;

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get completeProfile;

  /// No description provided for @sexTitle.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sexTitle;

  /// No description provided for @developedBy.
  ///
  /// In en, this message translates to:
  /// **'Developed By Therayu Team'**
  String get developedBy;

  /// No description provided for @aboutAppBody.
  ///
  /// In en, this message translates to:
  /// **'Therayu is your all-in-one physiotherapy companion — built to simplify online consultations, session tracking, and recovery monitoring for both doctors and patients.'**
  String get aboutAppBody;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get aboutBuild;

  /// No description provided for @aboutLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last Update'**
  String get aboutLastUpdate;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'© {year} Therayu. All rights reserved.'**
  String copyright(Object year);

  /// No description provided for @fbYogaRating.
  ///
  /// In en, this message translates to:
  /// **'Yoga rating'**
  String get fbYogaRating;

  /// No description provided for @fbYogaRatingSub.
  ///
  /// In en, this message translates to:
  /// **'Share your experience with Yoga instructor'**
  String get fbYogaRatingSub;

  /// No description provided for @emojiWorst.
  ///
  /// In en, this message translates to:
  /// **'Worst'**
  String get emojiWorst;

  /// No description provided for @emojiNotGood.
  ///
  /// In en, this message translates to:
  /// **'Not Good'**
  String get emojiNotGood;

  /// No description provided for @emojiFine.
  ///
  /// In en, this message translates to:
  /// **'Fine'**
  String get emojiFine;

  /// No description provided for @emojiLookGood.
  ///
  /// In en, this message translates to:
  /// **'Look Good'**
  String get emojiLookGood;

  /// No description provided for @emojiVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Very Good'**
  String get emojiVeryGood;

  /// No description provided for @fbAdditional.
  ///
  /// In en, this message translates to:
  /// **'Additional feedback'**
  String get fbAdditional;

  /// No description provided for @fbCommentsHint.
  ///
  /// In en, this message translates to:
  /// **'Add your comments...'**
  String get fbCommentsHint;

  /// No description provided for @fbAppRating.
  ///
  /// In en, this message translates to:
  /// **'App rating'**
  String get fbAppRating;

  /// No description provided for @fbServiceRating.
  ///
  /// In en, this message translates to:
  /// **'Your service rating'**
  String get fbServiceRating;

  /// No description provided for @fbSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit feedback'**
  String get fbSubmit;

  /// No description provided for @msgNeedAppointment.
  ///
  /// In en, this message translates to:
  /// **'You need an appointment before you can message a doctor. Book one first, then message them here.'**
  String get msgNeedAppointment;

  /// No description provided for @msgOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your messages. Please try again.'**
  String get msgOpenError;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @tabFaqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get tabFaqs;

  /// No description provided for @tabContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get tabContactUs;

  /// No description provided for @faq1Q.
  ///
  /// In en, this message translates to:
  /// **'How do I start a video consultation?'**
  String get faq1Q;

  /// No description provided for @faq1A.
  ///
  /// In en, this message translates to:
  /// **'Tap the Start Call button on your upcoming appointment card.'**
  String get faq1A;

  /// No description provided for @faq2Q.
  ///
  /// In en, this message translates to:
  /// **'Can I reschedule or cancel an appointment?'**
  String get faq2Q;

  /// No description provided for @faq2A.
  ///
  /// In en, this message translates to:
  /// **'Yes, you can reschedule or cancel from the appointment screen.'**
  String get faq2A;

  /// No description provided for @faq3Q.
  ///
  /// In en, this message translates to:
  /// **'What should I do if my doctor doesn\'t join?'**
  String get faq3Q;

  /// No description provided for @faq3A.
  ///
  /// In en, this message translates to:
  /// **'Please wait for a few minutes or contact support.'**
  String get faq3A;

  /// No description provided for @faq4Q.
  ///
  /// In en, this message translates to:
  /// **'How do I view my appointment details?'**
  String get faq4Q;

  /// No description provided for @faq4A.
  ///
  /// In en, this message translates to:
  /// **'Your appointment details are available on the schedule page.'**
  String get faq4A;

  /// No description provided for @faq5Q.
  ///
  /// In en, this message translates to:
  /// **'Is my video consultation secure?'**
  String get faq5Q;

  /// No description provided for @faq5A.
  ///
  /// In en, this message translates to:
  /// **'Yes, all consultations are encrypted and secure.'**
  String get faq5A;

  /// No description provided for @contactCustomerService.
  ///
  /// In en, this message translates to:
  /// **'Customer Service'**
  String get contactCustomerService;

  /// No description provided for @contactCustomerServiceInfo.
  ///
  /// In en, this message translates to:
  /// **'Our support team is available 9 AM – 6 PM.'**
  String get contactCustomerServiceInfo;

  /// No description provided for @contactWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get contactWebsite;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @noTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Your payment history will appear here.'**
  String get noTransactionsBody;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @invDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get invDescription;

  /// No description provided for @invStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get invStatus;

  /// No description provided for @invCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get invCategory;

  /// No description provided for @invMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get invMethod;

  /// No description provided for @invPaidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get invPaidTo;

  /// No description provided for @invReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get invReference;

  /// No description provided for @copyReceipt.
  ///
  /// In en, this message translates to:
  /// **'Copy receipt'**
  String get copyReceipt;

  /// No description provided for @receiptCopied.
  ///
  /// In en, this message translates to:
  /// **'Receipt copied to clipboard'**
  String get receiptCopied;

  /// No description provided for @docLoadAppointmentsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your appointments.'**
  String get docLoadAppointmentsError;

  /// No description provided for @docBookFirst.
  ///
  /// In en, this message translates to:
  /// **'Book a doctor first to share documents.'**
  String get docBookFirst;

  /// No description provided for @docShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with'**
  String get docShareWith;

  /// No description provided for @docShared.
  ///
  /// In en, this message translates to:
  /// **'Document shared with doctor'**
  String get docShared;

  /// No description provided for @docShareError.
  ///
  /// In en, this message translates to:
  /// **'Could not share document.'**
  String get docShareError;

  /// No description provided for @docUploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded to doctor'**
  String get docUploaded;

  /// No description provided for @docUploadError.
  ///
  /// In en, this message translates to:
  /// **'Could not upload.'**
  String get docUploadError;

  /// No description provided for @docWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What is this document for?'**
  String get docWhatFor;

  /// No description provided for @docNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Old MRI report, blood test, X-ray'**
  String get docNoteHint;

  /// No description provided for @docShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get docShare;

  /// No description provided for @docOpenError.
  ///
  /// In en, this message translates to:
  /// **'Could not open document.'**
  String get docOpenError;

  /// No description provided for @docsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load documents.'**
  String get docsLoadError;

  /// No description provided for @noDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get noDocuments;

  /// No description provided for @docRequested.
  ///
  /// In en, this message translates to:
  /// **'Document requested'**
  String get docRequested;

  /// No description provided for @docRequestedSub.
  ///
  /// In en, this message translates to:
  /// **'Requested by doctor • tap to upload'**
  String get docRequestedSub;

  /// No description provided for @docUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get docUpload;

  /// No description provided for @docSharedByYou.
  ///
  /// In en, this message translates to:
  /// **'Shared by you'**
  String get docSharedByYou;

  /// No description provided for @docSharedByDoctor.
  ///
  /// In en, this message translates to:
  /// **'Shared by doctor'**
  String get docSharedByDoctor;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
