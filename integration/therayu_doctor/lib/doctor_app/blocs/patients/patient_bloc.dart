import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/services/patient_service.dart';
import '../../models/medical_assessment/patient_model.dart';
import 'patient_events.dart';
import 'patient_states.dart';

class PatientBloc extends Bloc<PatientEvents, PatientStates> {
  final PatientService patientService = PatientService();
  final FlutterSecureStorage storage = FlutterSecureStorage();
  PatientBloc() : super(PatientInitial()) {
    on<LoadAllPatients>(_onLoadAllPatients);
    on<FilterPatients>(_onFilterPatients);
    on<SearchPatientByQuery>(_onSearchPatientByQuery);
  }

  void _onLoadAllPatients(
    LoadAllPatients event,
    Emitter<PatientStates> emit,
  ) async {
    try {
      emit(PatientLoading());
      String doctorId = await storage.read(key: "doctorId") ?? "0";
      final patients = await patientService.getAllPatients(doctorId);
      emit(
        PatientLoaded(
          allPatients: patients,
          filteredPatients: patients,
          selectedTab: 0,
        ),
      );
    } catch (e) {
      emit(PatientError(message: e.toString()));
    }
  }

  void _onFilterPatients(
    FilterPatients event,
    Emitter<PatientStates> emit,
  ) async {
    try {
      if (state is PatientLoaded) {
        final currentState = state as PatientLoaded;
        List<PatientModel> filteredPatientsList = currentState.allPatients.where((
          patient,
        ) {
          if (event.tabIndex == 1) {
            return patient.isNew;
          } else if (event.tabIndex == 2) {
            return !patient.isNew;
          }
          return true;
        }).toList();
        emit(
          currentState.copyWith(
            filteredPatients: filteredPatientsList,
            selectedTab: event.tabIndex,
          ),
        );
      }
    } catch (e) {
      emit(PatientError(message: e.toString()));
    }
  }

  void _onSearchPatientByQuery(
    SearchPatientByQuery event,
    Emitter<PatientStates> emit,
  ) async {
    if (state is PatientLoaded) {
      final currentState = state as PatientLoaded;
      final query = event.searchQuery.toLowerCase();

      List<PatientModel> searchedPatientList = currentState.filteredPatients.where((
          patient,
          ) {
        return patient.patientName.toLowerCase().contains(query) ||
            patient.condition.toLowerCase().contains(query);
      }).toList();

      emit(currentState.copyWith(filteredPatients: searchedPatientList));
    }
  }
}
