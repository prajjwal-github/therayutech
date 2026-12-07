import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/top_doctor/top_doctor_event.dart';
import 'package:therayu_user/blocs/top_doctor/top_doctor_state.dart';
import 'package:therayu_user/services/user_service.dart';

class TopDoctorBloc extends Bloc<TopDoctorEvent, TopDoctorState> {

  final UserService _userService = UserService();

  TopDoctorBloc() : super(TopDoctorInitial()) {
    on<LoadTopDoctor>(onLoadTopDoctor);
  }

  Future<void> onLoadTopDoctor(
    LoadTopDoctor event,
    Emitter<TopDoctorState> emit,
  ) async {
    emit(TopDoctorLoading());
    try {
      final topDoctorResponse = await _userService.getTopDoctors();
      emit(TopDoctorLoaded(topDoctorResponse: topDoctorResponse));
    } catch (e) {
      emit(TopDoctorError(message: e.toString()));
    }
  }
}
