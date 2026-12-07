abstract class PhysiotherapyAssessmentEvent {}

class ChangeAssessmentType extends PhysiotherapyAssessmentEvent {
  final String assessmentType;
  ChangeAssessmentType(this.assessmentType);
}
