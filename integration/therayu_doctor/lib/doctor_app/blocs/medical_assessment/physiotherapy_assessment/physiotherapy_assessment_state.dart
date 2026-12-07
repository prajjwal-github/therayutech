import 'package:equatable/equatable.dart';

class PhysioAssessmentTypeState extends Equatable {
  final String assessmentType;

  const PhysioAssessmentTypeState(this.assessmentType);

  @override
  List<Object> get props => [assessmentType];
}
