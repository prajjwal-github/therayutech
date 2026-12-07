import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/ayurvedic_assessment_data.dart';

abstract class AssessmentState extends Equatable {
  const AssessmentState();

  @override
  List<Object> get props => [];
}

class AssessmentInitial extends AssessmentState {}

class AssessmentLoading extends AssessmentState {}

class AssessmentLoaded extends AssessmentState {
  final int stepIndex;
  final AyurvedicAssessmentData data;

  const AssessmentLoaded({required this.stepIndex, required this.data});

  @override
  List<Object> get props => [stepIndex, data];

  AssessmentLoaded copyWith({int? stepIndex, AyurvedicAssessmentData? data}) {
    return AssessmentLoaded(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }
}

/// A locally-saved draft was found for this assessment. The screen offers the
/// doctor a choice to resume it or start fresh before any editing begins.
class AssessmentDraftAvailable extends AssessmentState {
  final int stepIndex;
  final AyurvedicAssessmentData data;
  final String? savedAt;

  const AssessmentDraftAvailable({
    required this.stepIndex,
    required this.data,
    this.savedAt,
  });

  @override
  List<Object> get props => [stepIndex, data, savedAt ?? ''];
}

class AssessmentError extends AssessmentState {
  final String message;

  const AssessmentError({required this.message});

  @override
  List<Object> get props => [message];
}
