import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_event.dart';
import 'package:therayu_user/blocs/lab/lab_state.dart';
import 'package:therayu_user/models/lab/lab_appointment_request_model.dart';
import 'package:therayu_user/models/lab/lab_model.dart';
import 'package:therayu_user/models/lab/lab_test_model.dart';
import 'package:therayu_user/services/lab_service.dart';

class LabBloc extends Bloc<LabEvent, LabState> {

  final LabService _service = LabService();

  LabBloc() : super(LabInitial()) {
    on<LoadLabs>(_onLoadLabs);
    on<LoadLabTests>(_onLoadLabTests);
    on<ToggleLabTest>(_onToggleTest);
    on<ClearLabSelection>(_onClearSelection);
    on<BookLabAppointment>(_onBookAppointment);
  }

  Future<void> _onLoadLabs(LoadLabs event, Emitter<LabState> emit) async {
    emit(LabListLoading());
    try {
      final labs = await _service.getLabs();
      emit(LabListLoaded(labs));
    } catch (e) {
      emit(LabListError(e.toString()));
    }
  }

  Future<void> _onLoadLabTests(
    LoadLabTests event,
    Emitter<LabState> emit,
  ) async {
    LabModel? selectedLab;
    if (state is LabListLoaded) {
      try {
        selectedLab = (state as LabListLoaded).labs.firstWhere(
          (l) => l.id == event.labId,
        );
      } catch (e) {
        debugPrint('Lab ${event.labId} not found in cached list: $e');
      }
    }

    emit(LabTestsLoading());
    try {
      final tests = await _service.getLabTests(event.labId);
      final lab =
          selectedLab ??
          LabModel(
            id: event.labId,
            name: 'Lab #${event.labId}',
            email: '',
            phone: '',
          );
      emit(LabTestsLoaded(lab: lab, tests: tests));
    } catch (e) {
      emit(LabTestsError(e.toString()));
    }
  }

  void _onToggleTest(ToggleLabTest event, Emitter<LabState> emit) {
    if (state is! LabTestsLoaded) return;
    final current = state as LabTestsLoaded;
    final updated = current.tests.map((t) {
      if (t.id == event.test.id) {
        return LabTestModel(
          id: t.id,
          testName: t.testName,
          description: t.description,
          price: t.price,
          isSelected: !t.isSelected,
        );
      }
      return t;
    }).toList();
    emit(LabTestsLoaded(lab: current.lab, tests: updated));
  }

  void _onClearSelection(ClearLabSelection event, Emitter<LabState> emit) {
    if (state is! LabTestsLoaded) return;
    final current = state as LabTestsLoaded;
    final updated = current.tests.map((t) {
      return LabTestModel(
        id: t.id,
        testName: t.testName,
        description: t.description,
        price: t.price,
        isSelected: false,
      );
    }).toList();
    emit(LabTestsLoaded(lab: current.lab, tests: updated));
  }

  Future<void> _onBookAppointment(
    BookLabAppointment event,
    Emitter<LabState> emit,
  ) async {
    emit(LabBookingInProgress());
    try {
      final req = LabAppointmentRequestModel(
        labId: event.labId,
        testName: event.testName,
        description: event.description,
        mode: event.mode,
        visitTime: event.visitTime.toIso8601String(),
        amount: event.amount,
      );
      await _service.bookLabAppointment(req);
      emit(LabBooked());
    } catch (e) {
      emit(LabBookingError(e.toString()));
    }
  }
}
