import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/community_assesssment_data.dart';

abstract class CommunityAssessmentState extends Equatable {
  const CommunityAssessmentState();

  @override
  List<Object> get props => [];
}

class CommunityAssessmentInitial extends CommunityAssessmentState {}

class CommunityAssessmentLoading extends CommunityAssessmentState {}

class CommunityAssessmentLoaded extends CommunityAssessmentState {
  final int stepIndex;
  final CommunityAssessmentData data;

  const CommunityAssessmentLoaded({
    required this.stepIndex,
    required this.data,
  });

  @override
  List<Object> get props => [stepIndex, data];

  CommunityAssessmentLoaded copyWith({
    int? stepIndex,
    CommunityAssessmentData? data,
  }) {
    return CommunityAssessmentLoaded(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }
}

/// A locally-saved draft was found for this assessment. The screen offers the
/// doctor a choice to resume it or start fresh before any editing begins.
class CommunityAssessmentDraftAvailable extends CommunityAssessmentState {
  final int stepIndex;
  final CommunityAssessmentData data;
  final String? savedAt;

  const CommunityAssessmentDraftAvailable({
    required this.stepIndex,
    required this.data,
    this.savedAt,
  });

  @override
  List<Object> get props => [stepIndex, data, savedAt ?? ''];
}

class CommunityAssessmentError extends CommunityAssessmentState {
  final String message;

  const CommunityAssessmentError({required this.message});

  @override
  List<Object> get props => [message];
}
