import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_user/auth/auth_apis.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/l10n/locale_controller.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_state.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_bloc.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_event.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_state.dart';
import 'package:therayu_user/screens/about_app_page.dart';
import 'package:therayu_user/screens/checkin/checkin_screen.dart';
import 'package:therayu_user/screens/goals_screen.dart';
import 'package:therayu_user/screens/guide_screen.dart';
import 'package:therayu_user/screens/message_doctor_screen.dart';
import 'package:therayu_user/screens/progress_photos_screen.dart';
import 'package:therayu_user/screens/treatment_consent_screen.dart';
import 'package:therayu_user/screens/exercise_library/condition_education_screen.dart';
import 'package:therayu_user/screens/exercise_library/exercise_preferences_screen.dart';
import 'package:therayu_user/screens/exercise_library/my_meditations_screen.dart';
import 'package:therayu_user/screens/documents_screen.dart';
import 'package:therayu_user/screens/feedback_page.dart';
import 'package:therayu_user/screens/help_center_page.dart';
import 'package:therayu_user/screens/lab/lab_result_preferences_screen.dart';
import 'package:therayu_user/screens/assessment_screen.dart';
import 'package:therayu_user/screens/payment_history_screen.dart';
import 'package:therayu_user/screens/pill_list_screen.dart';
import 'package:therayu_user/screens/user_profile_main_screen.dart';
import 'package:therayu_user/screens/user_settings/consultation_preferences_screen.dart';
import 'package:therayu_user/screens/user_settings/login_method_screen.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/services/user_service.dart';
import 'package:therayu_user/services/user_settings_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Single, unified settings page. Everything the patient can configure lives
/// here, grouped into collapsible (accordion) sections — no separate
/// "App Settings" page.
class UserSettingsHubScreen extends StatefulWidget {
  const UserSettingsHubScreen({super.key});

  @override
  State<UserSettingsHubScreen> createState() => _UserSettingsHubScreenState();
}

class _UserSettingsHubScreenState extends State<UserSettingsHubScreen> {
  bool _uploading = false;

  Future<void> _pickAndUploadPhoto() async {
    final t = AppLocalizations.of(context);
    // Let the patient take a new photo or choose one from the gallery.
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: Color(secondaryColor)),
              title: Text(t.takePhoto,
                  style: const TextStyle(fontFamily: 'PoppinsRegular')),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Color(secondaryColor)),
              title: Text(t.chooseFromGallery,
                  style: const TextStyle(fontFamily: 'PoppinsRegular')),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source, imageQuality: 80);
    if (image == null) return;
    setState(() => _uploading = true);
    try {
      final userId = await AppointmentService().getUserId();
      await UserService().uploadProfilePic(userId, image);
      if (mounted) {
        context.read<UserProfileBloc>().add(LoadUserProfileData());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.photoUpdated)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.photoUpdateFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => UserSettingsBloc()..add(LoadUserSettings()),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7F9),
        appBar: AppBar(
          // Show a back button whenever this page was pushed (e.g. from the
          // profile gear); as a bottom-nav tab root there's nothing to pop.
          automaticallyImplyLeading: false,
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Color(primaryColor)),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : null,
          title: Text(
            t.profileTitle,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: Color(primaryColor),
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: BlocListener<UserSettingsBloc, UserSettingsState>(
          listener: (context, state) {
            if (state is UserSettingsSaved) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t.settingsSaved),
                  backgroundColor: const Color(secondaryColor),
                  duration: const Duration(seconds: 2),
                ),
              );
            } else if (state is UserSettingsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t.settingsSaveFailed),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<UserProfileBloc, UserProfileState>(
            builder: (context, state) {
              final profile =
                  state is UserProfileLoaded ? state.userProfileModel : null;
              return ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  _ProfileBanner(
                    name: profile?.name ?? t.defaultPatient,
                    patientId: profile?.id ?? '—',
                    profileUrl: profile?.profileUrl,
                    gender: profile?.gender,
                    uploading: _uploading,
                    onCameraTap: _pickAndUploadPhoto,
                  ),
                  const SizedBox(height: 8),

                  // ── PERSONAL INFORMATION ─────────────────────────────
                  _Section(
                    title: t.secPersonalInfo,
                    icon: Icons.person_outline,
                    initiallyExpanded: true,
                    children: [
                      _SettingsRow(
                        icon: Icons.person_outline,
                        title: t.rowEditProfile,
                        subtitle: t.rowEditProfileSub,
                        onTap: () => Navigator.of(context, rootNavigator: true)
                            .pushNamed('edit_profile'),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.local_hospital_outlined,
                        title: t.rowMedicalHistory,
                        subtitle: t.rowMedicalHistorySub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const UserProfileMainScreen(
                                  initialTabIndex: 3)),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.folder_shared_outlined,
                        title: t.rowDocuments,
                        subtitle: t.rowDocumentsSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const DocumentsScreen()),
                        ),
                      ),
                    ],
                  ),

                  // ── HEALTH & WELLNESS ────────────────────────────────
                  _Section(
                    title: t.secHealthWellness,
                    icon: Icons.favorite_border,
                    children: [
                      _SettingsRow(
                        icon: Icons.self_improvement_outlined,
                        title: t.rowMyMeditations,
                        subtitle: t.rowMyMeditationsSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MyMeditationsScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.fitness_center_outlined,
                        title: t.rowExercisePrefs,
                        subtitle: t.rowExercisePrefsSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const ExercisePreferencesScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.menu_book_outlined,
                        title: t.rowUnderstandCondition,
                        subtitle: t.rowUnderstandConditionSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const ConditionEducationScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.flag_outlined,
                        title: t.rowMyGoals,
                        subtitle: t.rowMyGoalsSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GoalsScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.photo_camera_outlined,
                        title: t.rowProgressPhotos,
                        subtitle: t.rowProgressPhotosSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProgressPhotosScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.favorite_border,
                        title: t.rowWeeklyCheckin,
                        subtitle: t.rowWeeklyCheckinSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CheckinScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: t.rowMessageDoctor,
                        subtitle: t.rowMessageDoctorSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MessageDoctorScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.assignment_turned_in_outlined,
                        title: t.rowTreatmentConsent,
                        subtitle: t.rowTreatmentConsentSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const TreatmentConsentScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.medication_outlined,
                        title: t.rowPillReminder,
                        subtitle: t.rowPillReminderSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PillReminderScreen()),
                        ),
                      ),
                    ],
                  ),

                  // ── LAB ──────────────────────────────────────────────
                  _Section(
                    title: t.secLab,
                    icon: Icons.science_outlined,
                    children: [
                      _SettingsRow(
                        icon: Icons.science_outlined,
                        title: t.rowLabPrefs,
                        subtitle: t.rowLabPrefsSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const LabResultPreferencesScreen()),
                        ),
                      ),
                    ],
                  ),

                  // ── CONSULTATIONS ────────────────────────────────────
                  _Section(
                    title: t.secConsultations,
                    icon: Icons.calendar_today_outlined,
                    children: [
                      _SettingsRow(
                        icon: Icons.assignment_outlined,
                        title: t.rowMyAssessments,
                        subtitle: t.rowMyAssessmentsSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AssessmentScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.calendar_today_outlined,
                        title: t.rowConsultSettings,
                        subtitle: t.rowConsultSettingsSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const ConsultationPreferencesScreen()),
                        ),
                      ),
                    ],
                  ),

                  // ── PAYMENTS ─────────────────────────────────────────
                  _Section(
                    title: t.secPayments,
                    icon: Icons.receipt_long_outlined,
                    children: [
                      _SettingsRow(
                        icon: Icons.receipt_long_outlined,
                        title: t.rowPaymentHistory,
                        subtitle: t.rowPaymentHistorySub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PaymentHistoryScreen()),
                        ),
                      ),
                    ],
                  ),

                  // ── NOTIFICATIONS (merged from App Settings) ─────────
                  _Section(
                    title: t.secNotifications,
                    icon: Icons.notifications_none,
                    children: [
                      BlocBuilder<UserSettingsBloc, UserSettingsState>(
                        builder: (context, s) {
                          final settings = _settingsOf(s);
                          final isSaving = s is UserSettingsSaving;
                          return Column(
                            children: [
                              _ToggleRow(
                                title: t.toggleEnableNotif,
                                subtitle: t.toggleEnableNotifSub,
                                value: settings.notificationsEnabled,
                                enabled: !isSaving,
                                onChanged: (v) =>
                                    context.read<UserSettingsBloc>().add(
                                          SaveUserSettings(settings.copyWith(
                                              notificationsEnabled: v)),
                                        ),
                              ),
                              _Divider(),
                              _ToggleRow(
                                title: t.toggleApptReminders,
                                subtitle: t.toggleApptRemindersSub,
                                value: settings.appointmentReminders,
                                enabled: !isSaving,
                                onChanged: (v) =>
                                    context.read<UserSettingsBloc>().add(
                                          SaveUserSettings(settings.copyWith(
                                              appointmentReminders: v)),
                                        ),
                              ),
                              _Divider(),
                              _ToggleRow(
                                title: t.toggleSessionReminders,
                                subtitle: t.toggleSessionRemindersSub,
                                value: settings.sessionReminders,
                                enabled: !isSaving,
                                onChanged: (v) =>
                                    context.read<UserSettingsBloc>().add(
                                          SaveUserSettings(settings.copyWith(
                                              sessionReminders: v)),
                                        ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),

                  // ── LANGUAGE (merged) ────────────────────────────────
                  _Section(
                    title: t.language,
                    icon: Icons.translate_outlined,
                    children: [
                      BlocBuilder<UserSettingsBloc, UserSettingsState>(
                        builder: (context, s) {
                          final settings = _settingsOf(s);
                          final isSaving = s is UserSettingsSaving;
                          // Stored value stays English ('English'/'Hindi'/
                          // 'Marathi'); only the shown label + the app locale
                          // change per selection.
                          const codes = {
                            'English': 'en',
                            'Hindi': 'hi',
                            'Marathi': 'mr',
                          };
                          String label(String v) => v == 'English'
                              ? t.languageEnglish
                              : v == 'Hindi'
                                  ? t.languageHindi
                                  : t.languageMarathi;
                          return Column(
                            children: [
                              for (final lang in const [
                                'English',
                                'Hindi',
                                'Marathi'
                              ]) ...[
                                _LanguageRow(
                                  language: label(lang),
                                  selected: settings.language == lang,
                                  onTap: isSaving
                                      ? null
                                      : () {
                                          context.read<UserSettingsBloc>().add(
                                                SaveUserSettings(settings
                                                    .copyWith(language: lang)),
                                              );
                                          // Switch the app language immediately.
                                          ProviderScope.containerOf(context,
                                                  listen: false)
                                              .read(localeProvider.notifier)
                                              .setLocale(
                                                  Locale(codes[lang] ?? 'en'));
                                        },
                                ),
                                if (lang != 'Marathi') _Divider(),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),

                  // ── SUPPORT ──────────────────────────────────────────
                  _Section(
                    title: t.secSupport,
                    icon: Icons.help_outline,
                    children: [
                      _SettingsRow(
                        icon: Icons.menu_book_outlined,
                        title: t.rowHowToUse,
                        subtitle: t.rowHowToUseSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GuideScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.help_outline,
                        title: t.rowHelpSupport,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const HelpCenterPage()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.rate_review_outlined,
                        title: t.rowFeedback,
                        subtitle: t.rowFeedbackSub,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FeedbackPage()),
                        ),
                      ),
                    ],
                  ),

                  // ── ACCOUNT (merged) ─────────────────────────────────
                  _Section(
                    title: t.secAccount,
                    icon: Icons.settings_outlined,
                    children: [
                      _SettingsRow(
                        icon: Icons.lock_outline,
                        title: 'Login Method',
                        subtitle: 'Choose mobile or email OTP to sign in',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginMethodScreen()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.info_outline,
                        title: t.rowAboutApp,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AboutAppPage()),
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.privacy_tip_outlined,
                        title: t.rowPrivacyPolicy,
                        onTap: () => _showTextDialog(
                          context,
                          title: t.rowPrivacyPolicy,
                          body: t.privacyPolicyBody,
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.description_outlined,
                        title: t.rowTerms,
                        onTap: () => _showTextDialog(
                          context,
                          title: t.rowTerms,
                          body: t.termsBody,
                        ),
                      ),
                      _Divider(),
                      _SettingsRow(
                        icon: Icons.logout,
                        title: t.logout,
                        danger: true,
                        onTap: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  UserSettingsModel _settingsOf(UserSettingsState s) {
    if (s is UserSettingsLoaded) return s.settings;
    if (s is UserSettingsSaving) return s.settings;
    if (s is UserSettingsSaved) return s.settings;
    return const UserSettingsModel();
  }

  void _showTextDialog(BuildContext context,
      {required String title, required String body}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                color: Color(primaryColor))),
        content: SingleChildScrollView(
          child: Text(body,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular', fontSize: 13, height: 1.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).actionClose,
                style: const TextStyle(color: Color(secondaryColor))),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final t = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(t.logout,
            style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                color: Color(primaryColor))),
        content: Text(t.logoutConfirm,
            style: const TextStyle(fontFamily: 'PoppinsRegular')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.actionCancel, style: const TextStyle(color: Colors.grey)),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthApis().logout(context: context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t.logout),
          ),
        ],
      ),
    );
  }
}

// ── Collapsible section (accordion) ───────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool initiallyExpanded;

  const _Section({
    required this.title,
    required this.icon,
    required this.children,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(primaryColor).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: initiallyExpanded,
            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
            childrenPadding: const EdgeInsets.only(bottom: 6),
            leading: Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: const Color(secondaryColor).withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19, color: const Color(secondaryColor)),
            ),
            title: Text(
              title,
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w600,
                fontSize: 14.5,
                color: Color(primaryColor),
              ),
            ),
            iconColor: const Color(secondaryColor),
            collapsedIconColor: Colors.grey,
            children: children,
          ),
        ),
      ),
    );
  }
}

// ── Profile Banner ────────────────────────────────────────────────────────────

class _ProfileBanner extends StatelessWidget {
  final String name;
  final String patientId;
  final String? profileUrl;
  final String? gender;
  final bool uploading;
  final VoidCallback onCameraTap;

  const _ProfileBanner({
    required this.name,
    required this.patientId,
    this.profileUrl,
    this.gender,
    required this.uploading,
    required this.onCameraTap,
  });

  IconData get _genderIcon {
    switch (gender?.toUpperCase()) {
      case 'F':
      case 'FEMALE':
        return Icons.woman;
      case 'M':
      case 'MALE':
        return Icons.man;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final bool hasPhoto = profileUrl != null && profileUrl!.isNotEmpty;
    final genderLabel = () {
      switch (gender?.toUpperCase()) {
        case 'F':
        case 'FEMALE':
          return t.genderFemale;
        case 'M':
        case 'MALE':
          return t.genderMale;
        default:
          return null;
      }
    }();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(secondaryColor), Color(0xFF2E8791)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              // Avatar with a soft white ring.
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
                child: CircleAvatar(
                  radius: 46,
                  backgroundColor: Colors.white,
                  backgroundImage: hasPhoto ? NetworkImage(profileUrl!) : null,
                  child: hasPhoto
                      ? null
                      : Icon(_genderIcon,
                          size: 52, color: const Color(secondaryColor)),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: uploading ? null : onCameraTap,
                  child: Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4),
                      ],
                    ),
                    child: uploading
                        ? const Padding(
                            padding: EdgeInsets.all(6),
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Color(secondaryColor)),
                          )
                        : const Icon(Icons.camera_alt,
                            size: 15, color: Color(secondaryColor)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _chip(Icons.badge_outlined, t.idLabel(patientId)),
              if (genderLabel != null) _chip(_genderIcon, genderLabel),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Settings Row ──────────────────────────────────────────────────────────────

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;

  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? Colors.red : const Color(primaryColor);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color:
                    danger ? Colors.red.shade50 : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  size: 19,
                  color: danger ? Colors.red : Colors.grey.shade500),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: color,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 22),
          ],
        ),
      ),
    );
  }
}

// ── Toggle Row (notifications) ────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Color(primaryColor),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeThumbColor: const Color(secondaryColor),
            trackColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? const Color(secondaryColor).withValues(alpha: 0.3)
                  : Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Language Row ──────────────────────────────────────────────────────────────

class _LanguageRow extends StatelessWidget {
  final String language;
  final bool selected;
  final VoidCallback? onTap;

  const _LanguageRow({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                language,
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? const Color(secondaryColor)
                      : const Color(primaryColor),
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, color: Color(secondaryColor), size: 20),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: Colors.grey.shade100,
    );
  }
}
