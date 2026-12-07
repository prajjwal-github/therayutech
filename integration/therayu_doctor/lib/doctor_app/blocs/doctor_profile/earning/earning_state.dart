import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/earning/doctor_earning_model.dart';

abstract class EarningsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class EarningsLoading extends EarningsState {}

class EarningsLoaded extends EarningsState {
  final DoctorEarningsModel earnings;

  EarningsLoaded(this.earnings);

  @override
  List<Object?> get props => [earnings];
}

class EarningsError extends EarningsState {
  final String message;

  EarningsError(this.message);

  @override
  List<Object?> get props => [message];
}