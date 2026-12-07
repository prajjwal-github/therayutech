import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/doctor_app/blocs/patient_profile/patient_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/patient_profile/patient_profile_states.dart';
import 'package:therayu_doctor/services/patient_profile_service.dart';

class PatientProfileBloc
    extends Bloc<PatientProfileEvent, PatientProfileState> {
  final PatientProfileService _service = PatientProfileService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  PatientProfileBloc() : super(PatientProfileInitial()) {
    on<LoadPatientProfile>(_onLoad);
  }

  Future<void> _onLoad(
    LoadPatientProfile event,
    Emitter<PatientProfileState> emit,
  ) async {
    emit(PatientProfileLoading());
    try {
      final drIdStr = await _storage.read(key: 'doctorId') ?? '0';
      final drId = int.tryParse(drIdStr) ?? 0;
      final profile = await _service.fetchPatientProfile(drId, event.userId);
      emit(PatientProfileLoaded(profile));
    } catch (e) {
      emit(PatientProfileError(e.toString()));
    }
  }
}
