import 'package:bloc/bloc.dart';
import 'package:therayu_doctor/services/instructor_services.dart';
import 'package:therayu_doctor/yoga_app/blocs/instructor_profile/instructor_profile_events.dart';
import 'package:therayu_doctor/yoga_app/blocs/instructor_profile/instructor_profile_states.dart';

class InstructorProfileBloc
    extends Bloc<InstructorProfileEvent, InstructorProfileState> {
  final InstructorServices _service = InstructorServices();

  InstructorProfileBloc() : super(InstructorProfileLoading()) {
    on<LoadInstructorProfile>(_onLoadInstructorProfile);
  }

  Future<void> _onLoadInstructorProfile(
    LoadInstructorProfile event,
    Emitter<InstructorProfileState> emit,
  ) async {
    emit(InstructorProfileLoading());
    try {
      final results = await Future.wait([
        _service.getInstructorProfile(),
        _service.getInstructorFinance(),
        _service.getInstructorSuggestions(),
      ]);

      emit(
        InstructorProfileLoaded(
          profileData: results[0] as Map<String, dynamic>,
          financeData: results[1] as Map<String, dynamic>,
          suggestions: results[2] as List<Map<String, dynamic>>,
        ),
      );
    } catch (e) {
      emit(InstructorProfileError(e.toString()));
    }
  }
}
