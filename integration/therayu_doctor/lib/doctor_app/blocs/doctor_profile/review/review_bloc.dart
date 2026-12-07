import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_state.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/demo_data.dart';

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final DoctorServices _doctorServices;
  final Future<String> Function() _getDoctorId;

  ReviewBloc({
    DoctorServices? doctorServices,
    Future<String> Function()? getDoctorId,
  }) : _doctorServices = doctorServices ?? DoctorServices(),
       _getDoctorId = getDoctorId ??
           (() async =>
               await const FlutterSecureStorage().read(key: "doctorId") ?? '0'),
       super(ReviewInitial()) {
    on<LoadReviews>(_onLoadReviews);
  }

  void _onLoadReviews(LoadReviews event, Emitter<ReviewState> emit) async {
    emit(ReviewLoading());
    if (useDemoData) {
      emit(ReviewLoaded(feedBack: demoFeedback));
      return;
    }
    try {
      final String doctorId = await _getDoctorId();
      final feedBack = await _doctorServices.getReviews(doctorId);
      emit(ReviewLoaded(feedBack: feedBack));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }
}
