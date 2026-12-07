import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/create_affiliation.dart';

abstract class ClinicEvents extends Equatable {
  const ClinicEvents();

  @override
  List<Object?> get props => [];
}

class LoadClinics extends ClinicEvents {
  final List clinics;
  const LoadClinics(this.clinics);

  @override
  List<Object?> get props => [clinics];
}

class SearchClinic extends ClinicEvents {
  final String query;
  const SearchClinic({required this.query});

  @override
  List<Object?> get props => [query];
}

class UploadClinic extends ClinicEvents {
  final CreateAffiliation affiliation;
  const UploadClinic({required this.affiliation});

  @override
  List<Object?> get props => [];
}
