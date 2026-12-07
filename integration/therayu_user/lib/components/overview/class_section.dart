import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/models/overview/class_model.dart';
import 'package:therayu_user/utils/colors.dart';

class ClassSection extends StatelessWidget {
  final List<ClassModel> classes;
  const ClassSection({super.key, required this.classes});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Class",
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
          itemCount: classes.length,
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            final classModel = classes[index];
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
                          classModel.name,
                          style: const TextStyle(
                            color: Color(primaryColor),
                            fontFamily: "PoppinsRegular",
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.32,
                          ),
                        ),
                        Text(
                          classModel.address,
                          style: const TextStyle(
                            color: Color(0xFF797373),
                            fontFamily: "PoppinsRegular",
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -0.32,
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
      ],
    );
  }
}
