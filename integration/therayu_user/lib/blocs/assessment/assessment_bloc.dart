import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/assessment/assessment_event.dart';
import 'package:therayu_user/blocs/assessment/assessment_state.dart';
import 'package:therayu_user/models/assessment_model.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/appointment_service.dart';

class AssessmentBloc extends Bloc<AssessmentEvent, AssessmentState> {
  final ApiService _api = ApiService();

  AssessmentBloc() : super(AssessmentInitial()) {
    on<LoadAssessments>(_onLoad);
  }

  Future<void> _onLoad(
    LoadAssessments event,
    Emitter<AssessmentState> emit,
  ) async {
    emit(AssessmentLoading());
    try {
      final userId = await AppointmentService().getUserId();
      final raw = await _api.getAssessments(userId);
      final list = raw.map(AssessmentModel.fromJson).toList();
      emit(AssessmentLoaded(list));
    } catch (e) {
      emit(AssessmentError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
