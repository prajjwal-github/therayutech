import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/responses/top_doctor_response_model.dart';

abstract class TopDoctorState extends Equatable {
  const TopDoctorState();
  @override
  List<Object?> get props => [];
}

class TopDoctorInitial extends TopDoctorState {}

class TopDoctorLoading extends TopDoctorState {}

class TopDoctorLoaded extends TopDoctorState {
  final TopDoctorResponseModel topDoctorResponse;
  const TopDoctorLoaded({required this.topDoctorResponse});
  @override
  List<Object?> get props => [topDoctorResponse];
}

class TopDoctorError extends TopDoctorState {
  final String message;
  const TopDoctorError({required this.message});
  @override
  List<Object?> get props => [message];
}
