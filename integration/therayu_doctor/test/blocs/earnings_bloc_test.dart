import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_state.dart';
import 'package:therayu_doctor/doctor_app/models/earning/doctor_earning_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/graph_data_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/graph_response_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/history_reponse_model.dart';
import 'package:therayu_doctor/services/doctor_services.dart';

// ─── Fake service ─────────────────────────────────────────────────────────────

class _FakeDoctorServices extends DoctorServices {
  bool shouldThrow = false;
  String? lastPeriod;

  @override
  Future<DoctorEarningsModel> getEarnings({required String period}) async {
    if (shouldThrow) throw Exception('Network error');
    lastPeriod = period;
    return _makeEarnings(period);
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

DoctorEarningsModel _makeEarnings(String period) {
  return DoctorEarningsModel(
    earningGraph: GraphResponseModel(
      period: period,
      data: [GraphDataModel(label: 'Mon', amount: 100.0)],
    ),
    history: DoctorEarningsHistoryResponseModel(transactions: []),
  );
}

// ─── Tests ────────────────────────────────────────────────────────────────────

void main() {
  group('EarningsBloc — LoadEarnings', () {
    test('emits Loading then Loaded with WEEKLY period', () async {
      final fake = _FakeDoctorServices();
      final bloc = EarningsBloc(doctorServices: fake);

      final states = <EarningsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(LoadEarnings());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[0], isA<EarningsLoading>());
      expect(states[1], isA<EarningsLoaded>());
      final loaded = states[1] as EarningsLoaded;
      expect(loaded.earnings.earningGraph.period, 'WEEKLY');
      expect(fake.lastPeriod, 'WEEKLY');

      await sub.cancel();
      bloc.close();
    });

    test('emits Error when service throws', () async {
      final fake = _FakeDoctorServices()..shouldThrow = true;
      final bloc = EarningsBloc(doctorServices: fake);

      final states = <EarningsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(LoadEarnings());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[0], isA<EarningsLoading>());
      expect(states[1], isA<EarningsError>());

      await sub.cancel();
      bloc.close();
    });
  });

  group('EarningsBloc — ChangePeriod', () {
    test('emits Loading then Loaded with the requested period', () async {
      final fake = _FakeDoctorServices();
      final bloc = EarningsBloc(doctorServices: fake);

      final states = <EarningsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(ChangePeriod('MONTHLY'));
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[0], isA<EarningsLoading>());
      expect(states[1], isA<EarningsLoaded>());
      final loaded = states[1] as EarningsLoaded;
      expect(loaded.earnings.earningGraph.period, 'MONTHLY');
      expect(fake.lastPeriod, 'MONTHLY');

      await sub.cancel();
      bloc.close();
    });

    test('switching period twice reflects the last period', () async {
      final fake = _FakeDoctorServices();
      final bloc = EarningsBloc(doctorServices: fake);

      bloc.add(ChangePeriod('MONTHLY'));
      await Future.delayed(const Duration(milliseconds: 80));

      bloc.add(ChangePeriod('YEARLY'));
      await Future.delayed(const Duration(milliseconds: 100));

      expect(fake.lastPeriod, 'YEARLY');

      bloc.close();
    });

    test('emits Error on period change when service throws', () async {
      final fake = _FakeDoctorServices()..shouldThrow = true;
      final bloc = EarningsBloc(doctorServices: fake);

      final states = <EarningsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(ChangePeriod('WEEKLY'));
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states.last, isA<EarningsError>());

      await sub.cancel();
      bloc.close();
    });
  });
}
