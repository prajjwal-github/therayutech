import 'package:flutter_bloc/flutter_bloc.dart';
import 'physiotherapy_assessment_event.dart';
import 'physiotherapy_assessment_state.dart';

class PhysiotherapyAssessmentBloc
    extends Bloc<PhysiotherapyAssessmentEvent, PhysioAssessmentTypeState> {
  /// [initialType] is the assessment the doctor already chose in the picker
  /// ("Clinical" / "Neurological" / "Community"), so the page opens straight
  /// into it — no in-page type switcher needed.
  PhysiotherapyAssessmentBloc({String initialType = "Clinical"})
    : super(PhysioAssessmentTypeState(initialType)) {
    on<ChangeAssessmentType>(_onChangeAssessmentType);
  }

  void _onChangeAssessmentType(
    ChangeAssessmentType event,
    Emitter<PhysioAssessmentTypeState> emit,
  ) {
    emit(PhysioAssessmentTypeState(event.assessmentType));
  }
}
