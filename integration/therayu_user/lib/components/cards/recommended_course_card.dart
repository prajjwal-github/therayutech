import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/utils/colors.dart';

class RecommendedCourseCard extends StatelessWidget {
  final CourseModel course;
  const RecommendedCourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 264,
      width: 202,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            offset: const Offset(3, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(primaryColor).withAlpha(23),
          ),
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 4,
            spreadRadius: 0,
            color: const Color(primaryColor).withAlpha(64),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 162,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/anutom_image.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 16,
                    child: SvgPicture.asset(
                      'assets/icons/instructor_profile_icons/heart_outlined.svg',
                      height: 16,
                      width: 16,
                    ),
                  ),
                  Positioned(
                    left: 30,
                    bottom: 10,
                    child: Container(
                      height: 17,
                      width: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(21)
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            "assets/icons/instructor_profile_icons/star_filled.svg",
                            height: 8,
                            width: 8,
                          ),
                          const SizedBox(width: 4,),
                          Text(
                            course.rating.toString(),
                            style: const TextStyle(
                              color: Color(primaryColor),
                              fontWeight: FontWeight.w500,
                              fontSize: 10,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    bottom: 7,
                    child: Container(
                      height: 20,
                      width: 80,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(primaryColor),
                      ),
                      child: const Text(
                        "Book",
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          letterSpacing: 1.08,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 168,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "₹ ${course.price}",
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    color: Color(primaryColor),
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    letterSpacing: -0.32,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    color: Color(primaryColor),
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.32,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

