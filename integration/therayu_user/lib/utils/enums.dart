import 'package:therayu_user/l10n/app_localizations.dart';

enum CourseLevel { beginner, intermediate, advanced }
enum CourseType { personal, group }
enum CourseMode { online, offline }
enum WeekDay { mon, tue, wed, thu, fri, sat, sun }
enum ExerciseLevel { beginner, intermediate, advanced }
enum Consultation { online, inPerson }
enum AppointmentMode { homeConsult, videoConsult, onlineGroup, labVisit }
enum AppointmentStatus {
  pending,
  scheduled,
  confirmed,
  completed,
  reschedule,
  cancelled,
  rejected,
  missed,
}
enum TreatmentMode { inPerson, videoSession, hybrid }

extension CourseLevelX on CourseLevel {
  String get displayName {
    switch (this) {
      case CourseLevel.beginner:
        return 'Beginner';
      case CourseLevel.intermediate:
        return 'Intermediate';
      case CourseLevel.advanced:
        return 'Advance';
    }
  }
}

extension CourseTypeX on CourseType {
  String get displayName {
    switch (this) {
      case CourseType.personal:
        return 'Personal';
      case CourseType.group:
        return 'Group';
    }
  }
}

extension CourseModeX on CourseMode {
  String get displayName {
    switch (this) {
      case CourseMode.offline:
        return 'Offline';
      case CourseMode.online:
        return 'Online';
    }
  }
}

extension ExerciseLevelX on ExerciseLevel {
  String get displayName {
    switch (this) {
      case ExerciseLevel.beginner:
        return 'Beginner';
      case ExerciseLevel.intermediate:
        return 'Intermediate';
      case ExerciseLevel.advanced:
        return 'Advance';
    }
  }
}

extension ConsultatioinX on Consultation {
  String get displayName {
    switch (this) {
      case Consultation.online:
        return "Online";
      case Consultation.inPerson:
        return "In-Person";
    }
  }
}

extension ConsultationApiX on Consultation {
  String get apiValue {
    switch (this) {
      case Consultation.online:
        return "ONLINE";
      case Consultation.inPerson:
        return "OFFLINE";
    }
  }
}

extension AppointmentModeX on AppointmentMode {
  String get displayName {
    switch (this) {
      case AppointmentMode.labVisit:
        return 'Lab Visit';
      case AppointmentMode.homeConsult:
        return 'In-Person';
      case AppointmentMode.onlineGroup:
        return 'Online Group';
      case AppointmentMode.videoConsult:
        return 'Video Consult';
    }
  }

  /// Whether this mode is a video consultation that supports a call.
  /// In-person / home / lab visits are handled face-to-face — no call.
  bool get isOnline =>
      this == AppointmentMode.videoConsult ||
      this == AppointmentMode.onlineGroup;
}

extension AppointmentStatusX on AppointmentStatus {
  String get displayName {
    switch (this) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.scheduled:
        return 'Scheduled';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.reschedule:
        return 'Reschedule';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.rejected:
        return 'Rejected';
      case AppointmentStatus.missed:
        return 'Missed';
    }
  }
}

extension TreatmentModeX on TreatmentMode {
  String get displayName {
    switch (this) {
      case TreatmentMode.inPerson:
        return 'In-Person';
      case TreatmentMode.videoSession:
        return 'Video Sessions';
      case TreatmentMode.hybrid:
        return 'Hybrid';
    }
  }
}

// ── Localized names (en/hi/mr) for display in the UI. The English
// `displayName` getters stay for logging / non-UI use and API mapping. ──

extension AppointmentStatusL10n on AppointmentStatus {
  String localized(AppLocalizations t) {
    switch (this) {
      case AppointmentStatus.pending:
        return t.statusPending;
      case AppointmentStatus.scheduled:
        return t.statusScheduled;
      case AppointmentStatus.confirmed:
        return t.statusConfirmed;
      case AppointmentStatus.completed:
        return t.statusCompleted;
      case AppointmentStatus.reschedule:
        return t.statusReschedule;
      case AppointmentStatus.cancelled:
        return t.statusCancelled;
      case AppointmentStatus.rejected:
        return t.statusRejected;
      case AppointmentStatus.missed:
        return t.statusMissed;
    }
  }
}

extension AppointmentModeL10n on AppointmentMode {
  String localized(AppLocalizations t) {
    switch (this) {
      case AppointmentMode.labVisit:
        return t.modeLabVisit;
      case AppointmentMode.homeConsult:
        return t.modeInPerson;
      case AppointmentMode.onlineGroup:
        return t.modeOnlineGroup;
      case AppointmentMode.videoConsult:
        return t.modeVideoConsult;
    }
  }
}
