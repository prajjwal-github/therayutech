import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/models/overview/education_model.dart';
import 'package:therayu_user/utils/colors.dart';

/// Used by DoctorDetailsScreen — takes a flat list of degree/cert strings.
class EducationSection extends StatelessWidget {
  final List<String> educations;
  const EducationSection({super.key, required this.educations});

  @override
  Widget build(BuildContext context) {
    if (educations.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Education",
          style: TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 10),
        ListView.builder(
          itemCount: educations.length,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAEBCD),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: SvgPicture.asset(
                      "assets/icons/instructor_profile_icons/home_work_outlined.svg",
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        educations[index],
                        style: const TextStyle(
                          color: Color(primaryColor),
                          fontFamily: "PoppinsRegular",
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Used by InstructorDetailsScreen — takes rich EducationModel objects.
class InstructorEducationSection extends StatelessWidget {
  final List<EducationModel> educations;
  const InstructorEducationSection({super.key, required this.educations});

  @override
  Widget build(BuildContext context) {
    if (educations.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Education",
          style: TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 10),
        ListView.builder(
          itemCount: educations.length,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            final edu = educations[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAEBCD),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: SvgPicture.asset(
                      "assets/icons/instructor_profile_icons/home_work_outlined.svg",
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          edu.specialization,
                          style: const TextStyle(
                            color: Color(primaryColor),
                            fontFamily: "PoppinsRegular",
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.32,
                          ),
                        ),
                        Text(
                          edu.universityName,
                          style: const TextStyle(
                            color: Color(0xFF797373),
                            fontFamily: "PoppinsRegular",
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -0.32,
                          ),
                        ),
                        Text(
                          '${edu.start} – ${edu.end}',
                          style: const TextStyle(
                            color: Color(primaryColor),
                            fontFamily: "PoppinsRegular",
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
