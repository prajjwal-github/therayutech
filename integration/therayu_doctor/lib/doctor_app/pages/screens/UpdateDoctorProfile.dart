import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/clinic/clinic_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/update_doctor_profile/step1_personal_details.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/update_doctor_profile/step2_professional_details.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/update_doctor_profile/step3_clinics_details.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/update_doctor_profile/step4_registration_details.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/update_doctor_profile/step5_payment_and_bank_details.dart';

class UpdateDoctorProfile extends StatelessWidget {
  const UpdateDoctorProfile({super.key});

  @override
  Widget build(BuildContext context) {
    // Optional initial step (0-4) passed by the "Complete your profile"
    // checklist so it jumps straight to the missing section.
    final args = ModalRoute.of(context)?.settings.arguments;
    final initialStep = (args is int && args >= 0 && args < 5) ? args : 0;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
            create: (_) => UpdateDoctorProfileBloc(initialStep: initialStep)),
        BlocProvider(create: (_) => ClinicBloc()),
      ],
      child: BlocListener<UpdateDoctorProfileBloc, UpdateDoctorProfileState>(
        listener: (context, state) {
          if (state is UpdateDoctorProfileSaved) {
            // Defer to after the current frame and use the root navigator so
            // the route swap doesn't happen mid-build while this route is
            // being torn down (which left a black screen).
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
                'home',
                (Route<dynamic> route) => false,
              );
            });
          }
        },
        child: BlocBuilder<UpdateDoctorProfileBloc, UpdateDoctorProfileState>(
          builder: (context, state) {
            if (state is UpdateDoctorProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is UpdateDoctorProfileError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Couldn't load your profile. Please go back and try again.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              );
            }

            if (state is UpdateDoctorProfileLoaded) {
              switch (state.stepIndex) {
                case 0:
                  return const Step1PersonalDetails();
                case 1:
                  return const Step2ProfessionalDetails();
                case 2:
                  return const Step3ClinicsDetails();
                case 3:
                  return const Step4RegistrationDetails();
                case 4:
                  return const Step5PaymentAndBankDetails();
                default:
                  return const Step1PersonalDetails();
              }
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
