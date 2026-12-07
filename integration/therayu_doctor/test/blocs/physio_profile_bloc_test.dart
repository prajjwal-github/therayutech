import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_states.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/services/doctor_services.dart';

// ─── Fake service ─────────────────────────────────────────────────────────────

class _FakeDoctorServices extends DoctorServices {
  PhysioProfile profile;
  bool saveCalled = false;
  bool shouldThrowOnLoad = false;
  bool shouldThrowOnSave = false;
  UpdateDoctorProfileData? lastSavedData;

  _FakeDoctorServices({required this.profile});

  @override
  Future<PhysioProfile> getDoctorProfile() async {
    if (shouldThrowOnLoad) throw Exception('Network error');
    return profile;
  }

  @override
  Future<List<Affiliation>> getAllAffiliations() async => [];

  @override
  Future<http.Response> saveDoctorProfile(UpdateDoctorProfileData data) async {
    if (shouldThrowOnSave) throw Exception('Save failed');
    saveCalled = true;
    lastSavedData = data;
    return http.Response('OK', 200);
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

PhysioProfile _makeProfile({
  String fullName = 'Dr. Test',
  int experience = 5,
  String qualification = 'BPT',
  String college = 'Test College',
}) {
  return PhysioProfile(
    drId: 1,
    fullName: fullName,
    experience: experience,
    specialisation: 'Physiotherapy',
    qualification: qualification,
    college: college,
    availableTimeSlot: [],
  );
}

// ─── Tests ────────────────────────────────────────────────────────────────────

void main() {
  group('PhysioProfileBloc — LoadPhysioProfile', () {
    test('emits Loading then Loaded with profile data', () async {
      final profile = _makeProfile();
      final fake = _FakeDoctorServices(profile: profile);
      final bloc = PhysioProfileBloc(doctorServices: fake);

      final states = <PhysioProfileState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const LoadPhysioProfile());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[0], isA<PhysioProfileLoading>());
      expect(states[1], isA<PhysioProfileLoaded>());
      final loaded = states[1] as PhysioProfileLoaded;
      expect(loaded.profileData.fullName, 'Dr. Test');
      expect(loaded.profileData.experience, 5);

      await sub.cancel();
      bloc.close();
    });

    test('emits Error when service throws', () async {
      final fake = _FakeDoctorServices(profile: _makeProfile())
        ..shouldThrowOnLoad = true;
      final bloc = PhysioProfileBloc(doctorServices: fake);

      final states = <PhysioProfileState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const LoadPhysioProfile());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[0], isA<PhysioProfileLoading>());
      expect(states[1], isA<PhysioProfileError>());

      await sub.cancel();
      bloc.close();
    });
  });

  group('PhysioProfileBloc — UpdateProfile', () {
    test('calls saveDoctorProfile with correct data then reloads', () async {
      final profile = _makeProfile(experience: 3);
      final fake = _FakeDoctorServices(profile: profile);
      final bloc = PhysioProfileBloc(doctorServices: fake);

      bloc.add(const LoadPhysioProfile());
      await Future.delayed(const Duration(milliseconds: 100));

      bloc.add(
        UpdateProfile(UpdateDoctorProfileData(experience: '10')),
      );
      await Future.delayed(const Duration(milliseconds: 150));

      expect(fake.saveCalled, isTrue);
      expect(fake.lastSavedData?.experience, '10');

      bloc.close();
    });

    test('saves qualification and college together', () async {
      final fake = _FakeDoctorServices(profile: _makeProfile());
      final bloc = PhysioProfileBloc(doctorServices: fake);

      bloc.add(const LoadPhysioProfile());
      await Future.delayed(const Duration(milliseconds: 100));

      bloc.add(
        UpdateProfile(UpdateDoctorProfileData(
          qualification: 'MPT',
          college: 'New College',
        )),
      );
      await Future.delayed(const Duration(milliseconds: 150));

      expect(fake.lastSavedData?.qualification, 'MPT');
      expect(fake.lastSavedData?.college, 'New College');

      bloc.close();
    });

    test('does not reload when save fails', () async {
      final fake = _FakeDoctorServices(profile: _makeProfile())
        ..shouldThrowOnSave = true;
      final bloc = PhysioProfileBloc(doctorServices: fake);

      final states = <PhysioProfileState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const LoadPhysioProfile());
      await Future.delayed(const Duration(milliseconds: 100));

      final loadCount = states.whereType<PhysioProfileLoaded>().length;

      bloc.add(UpdateProfile(UpdateDoctorProfileData(experience: '7')));
      await Future.delayed(const Duration(milliseconds: 150));

      // No additional load should have happened
      expect(states.whereType<PhysioProfileLoaded>().length, loadCount);

      await sub.cancel();
      bloc.close();
    });
  });
}
