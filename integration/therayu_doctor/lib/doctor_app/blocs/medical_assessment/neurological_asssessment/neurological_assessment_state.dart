import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';

abstract class NeurologicalAssessmentState extends Equatable {
  const NeurologicalAssessmentState();

  @override
  List<Object> get props => [];
}

class NeurologicalAssessmentInitial extends NeurologicalAssessmentState {}

class NeurologicalAssessmentLoading extends NeurologicalAssessmentState {}

class NeurologicalAssessmentLoaded extends NeurologicalAssessmentState {
  final int stepIndex;
  final NeurologicalAssessmentData data;

  const NeurologicalAssessmentLoaded({
    required this.stepIndex,
    required this.data,
  });

  @override
  List<Object> get props => [stepIndex, data];

  NeurologicalAssessmentLoaded copyWith({
    int? stepIndex,
    NeurologicalAssessmentData? data,
  }) {
    return NeurologicalAssessmentLoaded(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }
}

/// A locally-saved draft was found for this assessment. The screen offers the
/// doctor a choice to resume it or start fresh before any editing begins.
class NeurologicalAssessmentDraftAvailable extends NeurologicalAssessmentState {
  final int stepIndex;
  final NeurologicalAssessmentData data;
  final String? savedAt;

  const NeurologicalAssessmentDraftAvailable({
    required this.stepIndex,
    required this.data,
    this.savedAt,
  });

  @override
  List<Object> get props => [stepIndex, data, savedAt ?? ''];
}

class NeurologicalAssessmentError extends NeurologicalAssessmentState {
  final String message;

  const NeurologicalAssessmentError({required this.message});

  @override
  List<Object> get props => [message];
}
