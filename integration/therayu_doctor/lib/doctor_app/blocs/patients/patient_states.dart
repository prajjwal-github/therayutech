import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/patient_model.dart';

abstract class PatientStates extends Equatable {
  const PatientStates();
  @override
  List<Object?> get props => [];
}

class PatientInitial extends PatientStates {
  final List<PatientModel> allPatients;
  final List<PatientModel> filteredPatients;
  final int selectedTab;

  const PatientInitial({
    this.allPatients = const [],
    this.filteredPatients = const [],
    this.selectedTab = 0,
  });
}

class PatientLoading extends PatientStates {}

class PatientLoaded extends PatientStates {
  final List<PatientModel> allPatients;
  final List<PatientModel> filteredPatients;
  final int selectedTab;

  const PatientLoaded({
    required this.allPatients,
    required this.filteredPatients,
    required this.selectedTab,
  });

  @override
  List<Object?> get props => [allPatients, filteredPatients, selectedTab];

  PatientLoaded copyWith({
    List<PatientModel>? allPatients,
    List<PatientModel>? filteredPatients,
    int? selectedTab,
  }) {
    return PatientLoaded(
      allPatients: allPatients ?? this.allPatients,
      filteredPatients: filteredPatients ?? this.filteredPatients,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}

class PatientError extends PatientStates {
  final String message;

  const PatientError({required this.message});

  @override
  List<Object?> get props => [message];
}
