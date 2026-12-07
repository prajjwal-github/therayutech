import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/demo_data.dart';
import 'physio_profile_events.dart';
import 'physio_profile_states.dart';

class PhysioProfileBloc extends Bloc<PhysioProfileEvent, PhysioProfileState> {
  final DoctorServices _services;

  PhysioProfileBloc({DoctorServices? doctorServices})
      : _services = doctorServices ?? DoctorServices(),
        super(PhysioProfileInitial()) {
    on<LoadPhysioProfile>(_onLoadPhysioProfile);
    on<UpdateProfile>(_onUpdateProfile);
  }

  Future<void> _onLoadPhysioProfile(
    LoadPhysioProfile event,
    Emitter<PhysioProfileState> emit,
  ) async {
    emit(PhysioProfileLoading());

    if (useDemoData) {
      emit(PhysioProfileLoaded(profileData: demoPhysioProfile));
      return;
    }

    try {
      final PhysioProfile data = await _services.getDoctorProfile();

      // Cache the specialisation + qualification so the assessment picker can
      // decide which assessment types this doctor is allowed to perform
      // (per the degree rules in Doctor assessment.docx).
      if (data.specialisation != null && data.specialisation!.isNotEmpty) {
        await AuthService.saveDoctorSpecialisation(data.specialisation!);
      }
      if (data.qualification != null && data.qualification!.isNotEmpty) {
        await AuthService.saveDoctorQualification(data.qualification!);
      }

      // Show the doctor's OWN clinics (returned in `address` by
      // getDoctorClinics, filtered by doctor id) — de-duplicated. The global
      // /api/affiliations list is only for the registration search; merging it
      // here previously showed every clinic in the system, with duplicates.
      final List<Clinics> ownClinics = <Clinics>[];
      final Set<String> seen = <String>{};
      for (final entry in (data.address ?? const [])) {
        if (entry is! Map) continue;
        final name = (entry['clinicName'] ?? entry['name'] ?? '').toString().trim();
        final city = (entry['city'] ?? entry['location'] ?? '').toString().trim();
        if (name.isEmpty) continue;
        if (seen.add('${name.toLowerCase()}|${city.toLowerCase()}')) {
          ownClinics.add(Clinics(name: name, location: city));
        }
      }
      emit(
        PhysioProfileLoaded(profileData: data.copyWith(clinics: ownClinics)),
      );
    } catch (e) {
      emit(PhysioProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfile event,
    Emitter<PhysioProfileState> emit,
  ) async {
    if (useDemoData) {
      emit(const PhysioProfileSaveSuccess());
      add(const LoadPhysioProfile());
      return;
    }
    try {
      final response = await _services.saveDoctorProfile(event.data);
      debugPrint('saveDoctorProfile status: ${response.statusCode}');
      debugPrint('saveDoctorProfile body: ${response.body}');
      // The backend returns 200 even when it fails (the failure is in the
      // body), so treat a body containing "fail"/"error" as a failure.
      final body = response.body.toLowerCase();
      final ok = response.statusCode >= 200 &&
          response.statusCode < 300 &&
          !body.contains('fail') &&
          !body.contains('error');
      if (ok) {
        emit(const PhysioProfileSaveSuccess());
        add(const LoadPhysioProfile());
      } else {
        emit(const PhysioProfileSaveError());
      }
    } catch (e) {
      debugPrint('saveDoctorProfile exception: $e');
      emit(const PhysioProfileSaveError());
    }
  }
}
