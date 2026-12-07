import 'package:therayu_user/models/assessment_model.dart';

abstract class AssessmentState {}

class AssessmentInitial extends AssessmentState {}

class AssessmentLoading extends AssessmentState {}

class AssessmentLoaded extends AssessmentState {
  final List<AssessmentModel> assessments;
  AssessmentLoaded(this.assessments);
}

class AssessmentError extends AssessmentState {
  final String message;
  AssessmentError(this.message);
}
