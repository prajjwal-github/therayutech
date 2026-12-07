import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_bloc.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_state.dart';
import 'package:therayu_doctor/yoga_app/pages/update_profile/step1_personal_details.dart';
import 'package:therayu_doctor/yoga_app/pages/update_profile/step2_professional_details.dart';
import 'package:therayu_doctor/yoga_app/pages/update_profile/step3_payment_details.dart';

class UpdateYogaProfile extends StatelessWidget {
  const UpdateYogaProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => YogaProfileBloc(),
      child: BlocBuilder<YogaProfileBloc, YogaProfileState>(
        builder: (context, state) {
          if (state is YogaProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is YogaProfileError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    "Couldn't load profile. Please try again.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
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

          if (state is YogaProfileLoaded) {
            switch (state.stepIndex) {
              case 0:
                return const Step1PersonalDetails();
              case 1:
                return const Step2ProfessionalDetails();
              case 2:
                return const Step3PaymentDetails();
              default:
                return const Step1PersonalDetails();
            }
          }

          return CircularProgressIndicator();
        },
      ),
    );
  }
}
