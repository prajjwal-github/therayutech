import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/lab/lab_model.dart';
import 'package:therayu_user/models/lab/lab_test_model.dart';

abstract class LabState extends Equatable {
  const LabState();
  @override
  List<Object?> get props => [];
}

class LabInitial extends LabState {}

// ── Lab list ──────────────────────────────────────────────
class LabListLoading extends LabState {}

class LabListLoaded extends LabState {
  final List<LabModel> labs;
  const LabListLoaded(this.labs);
  @override
  List<Object?> get props => [labs];
}

class LabListError extends LabState {
  final String message;
  const LabListError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Lab tests ─────────────────────────────────────────────
class LabTestsLoading extends LabState {}

class LabTestsLoaded extends LabState {
  final LabModel lab;
  final List<LabTestModel> tests;
  const LabTestsLoaded({required this.lab, required this.tests});
  @override
  List<Object?> get props => [lab, tests];
}

class LabTestsError extends LabState {
  final String message;
  const LabTestsError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Booking ───────────────────────────────────────────────
class LabBookingInProgress extends LabState {}

class LabBooked extends LabState {}

class LabBookingError extends LabState {
  final String message;
  const LabBookingError(this.message);
  @override
  List<Object?> get props => [message];
}
