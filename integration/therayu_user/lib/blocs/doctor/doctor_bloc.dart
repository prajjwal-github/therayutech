import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/doctor/doctor_event.dart';
import 'package:therayu_user/blocs/doctor/doctor_state.dart';
import 'package:therayu_user/services/user_service.dart';

class DoctorBloc extends Bloc<DoctorEvent, DoctorState> {

  final UserService userService = UserService();

  DoctorBloc() : super(DoctorInitial()) {
    on<LoadDoctorDetails>(_onLoadDoctorDetails);
    on<LoadDoctorAvailability>(_onLoadDoctorAvailability);
  }

  Future<void> _onLoadDoctorDetails(
    LoadDoctorDetails event,
    Emitter<DoctorState> emit,
  ) async {
    emit(DoctorLoading());
    try {
      final doctorProfileResponse = await userService.getDoctorDetails(
        event.doctorId,
      );
      emit(DoctorLoaded(doctorDetails: doctorProfileResponse));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> _onLoadDoctorAvailability(
    LoadDoctorAvailability event,
    Emitter<DoctorState> emit,
  ) async {
    emit(DoctorAvailabilityLoading());
    try {
      final doctorAvailability = await userService.getDoctorAvailability(
        event.doctorId,
        date: event.selectedDate,
      );
      debugPrint(
        "doctor availability loaded: ${doctorAvailability.length} slots",
      );
      emit(DoctorAvailabilityLoaded(doctorAvailability: doctorAvailability));
    } catch (e) {
      emit(DoctorAvailabilityError(e.toString()));
    }
  }
}
