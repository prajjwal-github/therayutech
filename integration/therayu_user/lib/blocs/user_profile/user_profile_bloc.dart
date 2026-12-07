import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_state.dart';
import 'package:therayu_user/models/user_profile/doctor_diagnosis_model.dart';
import 'package:therayu_user/models/user_profile/medical_report_model.dart';
import 'package:therayu_user/models/user_profile/personal_profile_model.dart';
import 'package:therayu_user/models/user_profile/progress_model.dart';
import 'package:therayu_user/models/user_profile/treatment_plan_model.dart';
import 'package:therayu_user/models/user_profile/user_profile_model.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/appointment_service.dart';

class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {

  final ApiService _apiService = ApiService();

  UserProfileBloc() : super(UserProfileInitial()) {
    on<LoadUserProfileData>(_onLoadUserProfileData);
    on<UpdateUserProfile>(_onUpdateUserProfile);
    on<SubmitProgressLog>(_onSubmitProgressLog);
    on<ToggleExerciseDone>(_onToggleExerciseDone);
  }

  Future<void> _onToggleExerciseDone(
    ToggleExerciseDone event,
    Emitter<UserProfileState> emit,
  ) async {
    try {
      final userId = await AppointmentService().getUserId();
      await _apiService.toggleExerciseDone(userId, event.exerciseId);
      // Reload so the exercise's checkbox state and the Progress Update
      // "Exercise Done" count both reflect the change.
      add(LoadUserProfileData());
    } catch (_) {
      // Non-fatal — leave the current state; the next reload will resync.
    }
  }

  Future<void> _onLoadUserProfileData(
    UserProfileEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(UserProfileLoading());
    try {
      final int userId = await AppointmentService().getUserId();

      final results = await Future.wait([
        _apiService
            .getUserProfile(userId)
            .catchError((_) => <String, dynamic>{}),
        _apiService
            .getDiagnosis(userId)
            .catchError((_) => <Map<String, dynamic>>[]),
        _apiService
            .getUserProgress(userId)
            .catchError((_) => <String, dynamic>{}),
        _apiService
            .getReports(userId)
            .catchError((_) => <Map<String, dynamic>>[]),
        // CR12: progressive-assessment deltas for the Progress Update tab.
        _apiService
            .getProgressUpdate(userId)
            .catchError((_) => <String, dynamic>{}),
        // CR12: the patient's treatment plan for the Treatment Plan tab.
        _apiService
            .getTreatmentPlan(userId)
            .catchError((_) => <String, dynamic>{}),
      ]);

      final profileData = results[0] as Map<String, dynamic>;
      final diagnosisList = (results[1] as List).cast<Map<String, dynamic>>();
      final progressData = results[2] as Map<String, dynamic>;
      final reportsRaw = (results[3] as List).cast<Map<String, dynamic>>();
      final progressUpdate = results[4] as Map<String, dynamic>;
      final treatmentPlanRaw = results[5] as Map<String, dynamic>;

      final allReports = reportsRaw
          .map((r) => MedicalReportModel.fromJson(r))
          .toList();

      // Split assessments (Clinical Tests) from every other uploaded report
      // (Diagnostic Reports). Using "not ASSESSMENT" as the diagnostic rule —
      // rather than an IMAGING/LAB allow-list — guarantees no uploaded report
      // is ever hidden just because it carries an unexpected/empty category.
      final clinicalTests = allReports
          .where((r) => (r.documentCategory ?? '').toUpperCase() == 'ASSESSMENT')
          .toList();

      final diagnosticReports = allReports
          .where((r) => (r.documentCategory ?? '').toUpperCase() != 'ASSESSMENT')
          .toList();

      final firstName = profileData['firstName'] as String? ?? '';
      final lastName = profileData['lastName'] as String? ?? '';
      final fullName = [
        firstName,
        lastName,
      ].where((s) => s.isNotEmpty).join(' ');

      final dobRaw = profileData['dob'] as String?;
      final userProfile = UserProfileModel(
        id: profileData['id']?.toString(),
        // The backend returns a presigned photo URL — was never mapped, so the
        // avatar always fell back to the placeholder even after uploading.
        profileUrl: profileData['profilePictureUrl'] as String?,
        name: fullName.isNotEmpty ? fullName : null,
        firstName: firstName.isNotEmpty ? firstName : null,
        middleName: profileData['middleName'] as String?,
        lastName: lastName.isNotEmpty ? lastName : null,
        gender: profileData['sex'] as String?,
        occupation: profileData['occupation'] as String?,
        bloodGroup: profileData['bloodGroup'] as String?,
        dob: dobRaw != null ? DateTime.tryParse(dobRaw) : null,
        address: profileData['city'] as String?,
        addressLine1: (profileData['address'] as Map<String, dynamic>?)?['addressLine1'] as String?,
        cityId: (profileData['address'] as Map<String, dynamic>?)?['cityId'] as int?,
        pincode: (profileData['address'] as Map<String, dynamic>?)?['pincode'] as String?,
        age: profileData['age'] as int?,
        height: (profileData['height'] as num?)?.toDouble(),
        weight: (profileData['weight'] as num?)?.toDouble(),
        personalProfile: _mapPersonalProfile(profileData, allReports),
        doctorDiagnosisModel: _mapDiagnosis(diagnosisList, treatmentPlanRaw),
        progressModel: _mapProgress(progressData, progressUpdate),
        treatmentPlanModel: _mapTreatmentPlan(treatmentPlanRaw),
        diagnosticReports: diagnosticReports.isEmpty ? null : diagnosticReports,
        clinicalTest: clinicalTests.isEmpty ? null : clinicalTests,
      );

      emit(UserProfileLoaded(userProfile));
    } catch (e) {
      emit(UserProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateUserProfile(
    UpdateUserProfile event,
    Emitter<UserProfileState> emit,
  ) async {
    final current = state;
    UserProfileModel? currentModel;
    if (current is UserProfileLoaded) currentModel = current.userProfileModel;
    else if (current is UserProfileSaved) currentModel = current.userProfileModel;

    emit(UserProfileLoading());
    try {
      final userId = await AppointmentService().getUserId();
      final response = await _apiService.patchUserProfile(userId, event.profileData);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Signal success (UI shows snackbar + pops), then reload the FULL
        // profile so every saved field — address, city, pincode, dob,
        // occupation, blood group — is fetched and displayed correctly.
        emit(UserProfileSaved(currentModel ?? UserProfileModel()));
        add(LoadUserProfileData());
      } else {
        emit(UserProfileError("Couldn't save profile. Please try again."));
        if (currentModel != null) emit(UserProfileLoaded(currentModel));
      }
    } catch (e) {
      emit(UserProfileError("Couldn't save profile. Please try again."));
      if (currentModel != null) emit(UserProfileLoaded(currentModel));
    }
  }

  Future<void> _onSubmitProgressLog(
    SubmitProgressLog event,
    Emitter<UserProfileState> emit,
  ) async {
    final current = state;
    UserProfileModel? model;
    // Extract the profile model from ANY state that carries it — previously only
    // Loaded/Submitted were handled, so after a failed save (ProgressLogError)
    // or from Submitting, the next save was silently dropped ("can't save").
    if (current is UserProfileLoaded) {
      model = current.userProfileModel;
    } else if (current is ProgressLogSubmitted) {
      model = current.userProfileModel;
    } else if (current is ProgressLogSubmitting) {
      model = current.userProfileModel;
    } else if (current is ProgressLogError) {
      model = current.userProfileModel;
    }
    if (model == null) return;

    emit(ProgressLogSubmitting(model));
    try {
      final userId = await AppointmentService().getUserId();
      await _apiService.postProgressLog(
        userId,
        painLevel: event.painLevel,
        mobility: event.mobility,
        notes: event.notes,
      );
      // Signal success, then reload the full profile so the new progress
      // entry is reflected on the dashboard and the Progress Update tab.
      emit(ProgressLogSubmitted(model));
      add(LoadUserProfileData());
    } catch (e) {
      emit(ProgressLogError(model, 'Could not save progress log. Please try again.'));
    }
  }

  PersonalProfileModel _mapPersonalProfile(
    Map<String, dynamic> data,
    List<MedicalReportModel> allReports,
  ) {
    // Previous Reports: source from the already-fetched reports list. Include
    // BOTH uploaded documents (with a presigned file URL) AND assessment
    // entries (which have no file — the row opens the assessment view instead),
    // so a patient whose only records are assessments still sees them. Newest
    // first, capped at the 3 the design shows.
    final sortedReports = [...allReports]
      ..sort((a, b) =>
          (b.date ?? DateTime(1900)).compareTo(a.date ?? DateTime(1900)));

    return PersonalProfileModel(
      visitsDone: data['totalVisits'] as int? ?? 0,
      lastVisit: data['lastVisit'] != null
          ? DateTime.tryParse(data['lastVisit'] as String) ?? DateTime.now()
          : DateTime.now(),
      // Tolerate numeric values arriving as doubles (e.g. height 170.5) — a
      // hard `as int?` cast would throw and fail the whole profile load.
      age: (data['age'] as num?)?.toInt(),
      heightCm: (data['height'] as num?)?.toInt(),
      weightKg: (data['weight'] as num?)?.toInt(),
      healthSummary: HealthSummaryModel(
        issue: (data['issues'] as List?)?.join(', ') ?? '',
        // Was never mapped, so it always rendered blank even when the patient
        // had a current medication on file.
        medications: data['currentMedication'] as String? ?? '',
        lifeStyle: (data['lifestyle'] as List?)?.join(', ') ?? '',
        minSleep: _parseSleepMin(data['sleep']),
        maxSleep: _parseSleepMax(data['sleep']),
      ),
      reports: sortedReports
          .take(3)
          .map(
            (r) => ProfileReportModel(
              date: r.date,
              file: r.type.isNotEmpty ? r.type : 'Report',
              fileUrl: r.file,
              category: r.documentCategory,
            ),
          )
          .toList(),
    );
  }

  DoctorDiagnosisModel? _mapDiagnosis(
    List<Map<String, dynamic>> list,
    Map<String, dynamic> treatmentPlanRaw,
  ) {
    if (list.isEmpty) return null;
    // The backend returns a row per appointment; an appointment with no
    // completed assessment has all-empty clinical fields. Pick the first one
    // that actually carries a diagnosis so we don't render blank "Condition:"
    // rows — if none has data, show the "No diagnosis yet" empty state.
    bool hasDiagnosis(Map<String, dynamic> e) =>
        ((e['condition'] as String?)?.trim().isNotEmpty ?? false) ||
        ((e['affectedArea'] as String?)?.trim().isNotEmpty ?? false) ||
        ((e['severity'] as String?)?.trim().isNotEmpty ?? false) ||
        ((e['duration'] as int?) ?? 0) > 0 ||
        // A named assessment / routine is meaningful even with no condition set.
        ((e['assessmentType'] as String?)?.trim().isNotEmpty ?? false) ||
        ((e['planName'] as String?)?.trim().isNotEmpty ?? false);
    final d = list.firstWhere(hasDiagnosis, orElse: () => <String, dynamic>{});
    if (d.isEmpty) return null;
    // Prescribed medicines aren't on the /diagnosis payload, but they're part
    // of the same clinical plan — reuse the treatment plan's medicines so the
    // Doctor Diagnosis tab's "Prescribed Medicines" section isn't always empty.
    final meds = (treatmentPlanRaw['medicines'] as List? ?? []).map((m) {
      final freq = (m['frequency'] ?? '').toString();
      final xTimes =
          int.tryParse(RegExp(r'\d+').firstMatch(freq)?.group(0) ?? '') ?? 0;
      return MedicineModel(
        name: (m['name'] ?? '').toString(),
        xTimes: xTimes,
        xDays: (m['durationDays'] as int?) ?? 0,
        dosage: (m['dosage'] ?? '').toString(),
        frequencyText: freq,
      );
    }).toList();
    return DoctorDiagnosisModel(
      assessmentType: d['assessmentType'] as String?,
      planName: d['planName'] as String?,
      doctor: DoctorWithIdNameModel(
        id: '',
        doctorName: d['doctorName'] as String? ?? '',
        speciality: d['doctorSpeciality'] as String? ?? '',
        profileUrl: '',
      ),
      diagnosisSummary: DiagnosisSummaryModel(
        condition: d['condition'] as String? ?? '',
        affectedArea: d['affectedArea'] as String? ?? '',
        severity: d['severity'] as String? ?? '',
        duration: d['duration'] as int? ?? 0,
        probableCause: d['probableCause'] as String? ?? '',
      ),
      prescribedMedicines: meds,
    );
  }

  ProgressModel? _mapProgress(
    Map<String, dynamic> data,
    Map<String, dynamic> progressUpdate,
  ) {
    // CR12: prefer real progressive-assessment deltas when the patient has had
    // a follow-up assessment. This fills fields the old yoga-based /progress
    // left blank/zero (forward/backward bend, focus, improvement, functional
    // activity). Falls back to the legacy mapping below when absent.
    final current = progressUpdate['current'] as Map<String, dynamic>?;
    if (current != null) {
      final previous = progressUpdate['previous'] as Map<String, dynamic>?;
      final rom = current['romData'] as Map<String, dynamic>?;
      final prevRom = previous?['romData'] as Map<String, dynamic>?;
      int romFor(Map<String, dynamic>? r, List<String> sites, String key) {
        if (r == null) return 0;
        for (final s in sites) {
          final entry = r[s] as Map<String, dynamic>?;
          final v = int.tryParse('${entry?[key] ?? ''}');
          if (v != null) return v;
        }
        return 0;
      }

      final improvements =
          (current['improvements'] as List?)?.map((e) => '$e').toList() ??
              const [];
      final functional =
          (current['functionalActivities'] as List?)?.map((e) => '$e').toList() ??
              const [];

      return ProgressModel(
        exerciseAllotted: (progressUpdate['exerciseAllotted'] as int?) ?? 0,
        exerciseDone: (progressUpdate['exerciseDone'] as int?) ?? 0,
        pastPain: (previous?['painLevel'] as int?) ?? 0,
        presentPain: (current['painLevel'] as int?) ?? 0,
        pastMobility: ((previous?['mobility'] as int?) ?? 0) / 100.0,
        presentMobility: ((current['mobility'] as int?) ?? 0) / 100.0,
        pastForwardBend: romFor(prevRom, const ['Lower Back', 'Hip'], 'affectedROM'),
        presentForwardBend: romFor(rom, const ['Lower Back', 'Hip'], 'affectedROM'),
        pastBackwardBend: romFor(prevRom, const ['Lower Back', 'Hip'], 'compared'),
        presentBackwardBend: romFor(rom, const ['Lower Back', 'Hip'], 'compared'),
        progress: current['mobilityCompared'] as String? ?? '',
        functionActivity: functional.join(', '),
        focus: current['focus'] as String? ?? '',
        improvement: improvements.join(', '),
        painSeries: ((progressUpdate['painSeries'] as List?) ?? [])
            .map((e) => PainPoint(
                  date: (e['date'] ?? '').toString(),
                  pain: (e['pain'] as num?)?.toInt() ?? 0,
                ))
            .toList(),
      );
    }

    final physio = data['physiotherapy'] as Map<String, dynamic>?;
    final yoga = data['yoga'] as Map<String, dynamic>?;
    if (physio == null && yoga == null) return null;

    final painLevel = (physio?['painLevel'] as num?)?.toDouble() ?? 0.0;
    final painReduction =
        (physio?['painReductionPercentage'] as num?)?.toDouble() ?? 0.0;
    final pastPain = (painLevel + (painLevel * painReduction / 100))
        .round()
        .clamp(0, 10);

    return ProgressModel(
      exerciseAllotted: (yoga?['totalCourses'] as int?) ?? 0,
      exerciseDone: (yoga?['completedCourses'] as int?) ?? 0,
      pastPain: pastPain,
      presentPain: painLevel.round().clamp(0, 10),
      pastMobility: 0.5,
      presentMobility: _parseMobility(physio?['mobility'] as String?),
      pastForwardBend: 0,
      presentForwardBend: 0,
      pastBackwardBend: 0,
      presentBackwardBend: 0,
      progress: yoga?['progressLevel'] as String? ?? '',
      functionActivity: '',
      focus: '',
      improvement: '',
    );
  }

  /// CR12: map the treatment-plan payload to the tab's model. Returns null when
  /// there's no plan so the tab shows its "No treatment plan yet" state.
  TreatmentPlanModel? _mapTreatmentPlan(Map<String, dynamic> data) {
    if (data.isEmpty) return null;
    final exercises = (data['exercises'] as List? ?? [])
        .map((e) => ExerciseModel(
              id: (e['id'] as num?)?.toInt(),
              exercise: (e['exercise'] ?? '').toString(),
              duration: (e['duration'] ?? '').toString(),
              reps: (e['reps'] ?? '').toString(),
              completed: e['completed'] == true,
            ))
        .toList();
    // The plan's prescribed medicines were fetched but never mapped, so the
    // Prescribed Medicines section had nothing to show.
    final medicines = (data['medicines'] as List? ?? [])
        .map((m) => PrescribedMedicineModel(
              name: (m['name'] ?? '').toString(),
              dosage: (m['dosage'] ?? '').toString(),
              frequency: (m['frequency'] ?? '').toString(),
              durationDays: (m['durationDays'] as int?) ?? 0,
            ))
        .toList();
    return TreatmentPlanModel(
      consultingDoctor: (data['consultingDoctor'] ?? '').toString(),
      physiotherapist: (data['physiotherapist'] ?? '').toString(),
      mode: (data['mode'] ?? '').toString(),
      duration: Duration(days: (data['durationDays'] as int?) ?? 0),
      frequency: (data['frequency'] as int?) ?? 0,
      treatmentSessions: (data['sessions'] as List? ?? [])
          .map((s) => TreatmentSessionModel(
                weekLabel: (s['weekLabel'] ?? '').toString(),
                focusArea: (s['focusArea'] ?? '').toString(),
                keyExercise: (s['keyExercises'] ?? '').toString(),
                duration: (s['durationMins'] as int?) ?? 0,
                progress: ((s['progressPercent'] as num?)?.toDouble() ?? 0) / 100.0,
              ))
          .toList(),
      exerciseAllotted: exercises,
      prescribedMedicines: medicines,
      reviewDate: DateTime.now(),
      tip: (data['notes'] ?? '').toString(),
    );
  }

  double _parseMobility(String? mobility) {
    if (mobility == null) return 0.5;
    switch (mobility.toUpperCase()) {
      case 'FULL':
        return 1.0;
      case 'GOOD':
        return 0.75;
      case 'MODERATE':
        return 0.5;
      case 'LIMITED':
        return 0.25;
      default:
        return 0.5;
    }
  }

  int _parseSleepMin(dynamic sleep) {
    if (sleep == null) return 0;
    final s = sleep.toString();
    final match = RegExp(r'(\d+)').firstMatch(s);
    return match != null ? int.tryParse(match.group(1)!) ?? 0 : 0;
  }

  int _parseSleepMax(dynamic sleep) {
    if (sleep == null) return 0;
    final s = sleep.toString();
    final matches = RegExp(r'(\d+)').allMatches(s).toList();
    if (matches.length >= 2) return int.tryParse(matches[1].group(1)!) ?? 0;
    if (matches.length == 1) return int.tryParse(matches[0].group(1)!) ?? 0;
    return 0;
  }
}
