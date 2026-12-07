import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/demo_data.dart';
import 'earning_event.dart';
import 'earning_state.dart';

class EarningsBloc extends Bloc<EarningsEvent, EarningsState> {
  final DoctorServices _doctorService;

  EarningsBloc({DoctorServices? doctorServices})
      : _doctorService = doctorServices ?? DoctorServices(),
        super(EarningsLoading()) {
    on<LoadEarnings>(_load);
    on<ChangePeriod>(_changePeriod);
  }

  Future<void> _load(LoadEarnings event, Emitter<EarningsState> emit) async {
    emit(EarningsLoading());
    if (useDemoData) {
      emit(EarningsLoaded(demoEarnings("WEEKLY")));
      return;
    }
    try {
      final result = await _doctorService.getEarnings(period: "WEEKLY");
      emit(EarningsLoaded(result));
    } catch (e) {
      emit(EarningsError(e.toString()));
    }
  }

  Future<void> _changePeriod(
    ChangePeriod event,
    Emitter<EarningsState> emit,
  ) async {
    emit(EarningsLoading());
    if (useDemoData) {
      emit(EarningsLoaded(demoEarnings(event.period)));
      return;
    }
    try {
      final result = await _doctorService.getEarnings(period: event.period);
      emit(EarningsLoaded(result));
    } catch (e) {
      emit(EarningsError(e.toString()));
    }
  }
}
