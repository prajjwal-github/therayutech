import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/lab/lab_test_model.dart';

abstract class LabEvent extends Equatable {
  const LabEvent();
  @override
  List<Object?> get props => [];
}

class LoadLabs extends LabEvent {}

class LoadLabTests extends LabEvent {
  final int labId;
  const LoadLabTests(this.labId);
  @override
  List<Object?> get props => [labId];
}

class ToggleLabTest extends LabEvent {
  final LabTestModel test;
  const ToggleLabTest(this.test);
  @override
  List<Object?> get props => [test.id];
}

class ClearLabSelection extends LabEvent {}

class BookLabAppointment extends LabEvent {
  final int labId;
  final String testName;
  final String? description;
  final String mode;
  final DateTime visitTime;
  final double amount;

  const BookLabAppointment({
    required this.labId,
    required this.testName,
    this.description,
    required this.mode,
    required this.visitTime,
    required this.amount,
  });

  @override
  List<Object?> get props => [labId, testName, mode, visitTime, amount];
}
