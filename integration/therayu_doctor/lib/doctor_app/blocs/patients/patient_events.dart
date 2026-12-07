import 'package:equatable/equatable.dart';

abstract class PatientEvents extends Equatable {
  const PatientEvents();
  @override
  List<Object?> get props => [];
}

class LoadAllPatients extends PatientEvents {
  const LoadAllPatients();
  @override
  List<Object?> get props => [];
}

class FilterPatients extends PatientEvents {
  final int tabIndex;
  const FilterPatients({required this.tabIndex});

  @override
  List<Object?> get props => [tabIndex];
}

class SearchPatientByQuery extends PatientEvents {
  final String searchQuery;

  const SearchPatientByQuery({required this.searchQuery});

  @override
  List<Object?> get props => [searchQuery];
}
