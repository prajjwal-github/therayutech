import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/clinical_assessment_data.dart';

abstract class ClinicalAssessmentState extends Equatable {
  const ClinicalAssessmentState();

  @override
  List<Object> get props => [];
}

class ClinicalAssessmentInitial extends ClinicalAssessmentState {}

class ClinicalAssessmentLoading extends ClinicalAssessmentState {}

class ClinicalAssessmentLoaded extends ClinicalAssessmentState {
  final int stepIndex;
  final ClinicalAssessmentData data;

  const ClinicalAssessmentLoaded({required this.stepIndex, required this.data});

  @override
  List<Object> get props => [stepIndex, data];

  ClinicalAssessmentLoaded copyWith({
    int? stepIndex,
    ClinicalAssessmentData? data,
  }) {
    return ClinicalAssessmentLoaded(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }
}

/// A locally-saved draft was found for this assessment. The screen offers the
/// doctor a choice to resume it or start fresh before any editing begins.
class ClinicalAssessmentDraftAvailable extends ClinicalAssessmentState {
  final int stepIndex;
  final ClinicalAssessmentData data;
  final String? savedAt;

  const ClinicalAssessmentDraftAvailable({
    required this.stepIndex,
    required this.data,
    this.savedAt,
  });

  @override
  List<Object> get props => [stepIndex, data, savedAt ?? ''];
}

class ClinicalAssessmentError extends ClinicalAssessmentState {
  final String message;

  const ClinicalAssessmentError({required this.message});

  @override
  List<Object> get props => [message];
}
