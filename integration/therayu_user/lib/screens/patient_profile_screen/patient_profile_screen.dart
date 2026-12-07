import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_bloc.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/screens/patient_profile_screen/patient_profile_step1.dart';
import 'package:therayu_user/screens/patient_profile_screen/patient_profile_step2.dart';
import 'package:therayu_user/screens/patient_profile_screen/patient_profile_step3.dart';

class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientProfileBloc(),
      child: const _PatientProfileBody(),
    );
  }
}

class _PatientProfileBody extends StatelessWidget {
  const _PatientProfileBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PatientProfileBloc, PatientProfileState>(
      listener: (context, state) {
        if (state is PatientProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).profileSaveFailed), backgroundColor: Colors.red),
          );
        }

        if (state is PatientProfileSubmitted) {
          Navigator.of(context, rootNavigator: true)
              .pushNamedAndRemoveUntil('home', (route) => false);
        }
      },
      builder: (context, state) {
        if (state is PatientProfileLoading) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context).creatingProfile,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is PatientProfileLoaded) {
          switch (state.stepIndex) {
            case 0:
              return PatientProfileStep1Personal();
            case 1:
              return PatientProfileStep2Contact();
            case 2:
              return PatientProfileStep3Medical();
            default:
              return PatientProfileStep1Personal();
          }
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
