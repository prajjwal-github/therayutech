import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/instructor/instructor_bloc.dart';
import 'package:therayu_user/blocs/instructor/instructor_state.dart';
import 'package:therayu_user/components/loading_state/loading_details_state.dart';
import 'package:therayu_user/components/overview/class_section.dart';
import 'package:therayu_user/components/overview/education_section.dart' show InstructorEducationSection;
import 'package:therayu_user/components/overview/experience_section.dart';
import 'package:therayu_user/components/overview/licensing_section.dart';
import 'package:therayu_user/models/instructor_model.dart';
import 'package:therayu_user/utils/colors.dart';

class InstructorDetailsScreen extends StatelessWidget {
  final InstructorModel? instructor;
  final bool isLoading;
  const InstructorDetailsScreen({
    super.key,
    this.instructor,
    this.isLoading = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InstructorBloc, InstructorState>(
      builder: (context, state) {
        if (isLoading) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: LoadingDetailsState(),
            ),
          );
        }

        if(!isLoading && instructor == null) {
          return Center(child: Text("No Data Found!"));
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAboutInstructor(instructor!.bio),
                const SizedBox(height: 16.0),
                ExperienceSection(experiences: instructor!.experiences),
                ClassSection(classes: instructor!.classes),
                InstructorEducationSection(educations: instructor!.educations),
                LicensingSection(licenses: instructor!.licenses),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAboutInstructor(String about) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "About Instructor",
          style: TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          about,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(0xFF797373),
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
