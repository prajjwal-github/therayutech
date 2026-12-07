import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/enums.dart';

class CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onEnrollPressed;
  final Widget? leftWidget;
  final bool showInstructorName;
  final Widget? slideButton;
  final bool showExpiry;
  const CourseCard({
    super.key,
    required this.course,
    required this.onEnrollPressed,
    this.leftWidget,
    this.showInstructorName = true,
    this.slideButton,
    this.showExpiry = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      height: 160,
      width: double.infinity,
      child: Stack(
        children: [
          // background image
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                course.type.name == "group"
                    ? "assets/images/bhramari_image.png"
                    : "assets/images/shwasasan_image.png",
                fit: BoxFit.cover,
              ),
            ),
          ),

          // gradient color
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(primaryColor).withAlpha(135),
                    const Color(primaryColor).withAlpha(79),
                  ],
                ),
              ),
            ),
          ),

          // level badge
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: _getLevelColor(course.level),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                course.level.name,
                style: TextStyle(
                  color: const Color(0xFFFFFFFF),
                  fontFamily: "PoppinsRegular",
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),

          // rating badge
          Positioned(
            right: showExpiry ? 2 : 0,
            top: showExpiry ? 2 : 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: showExpiry ? const Color(0xFFFFFFFF): const Color(secondaryColor).withAlpha(143),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
              ),
              child: showExpiry
              ? Text(
                "Expire in 12 days",
                style: TextStyle(
                  color: const Color(0xFFE33629),
                  fontFamily: "PoppinsRegular",
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                ),
              )
              : Row(
                children: [
                  SvgPicture.asset(
                    "assets/icons/instructor_profile_icons/rating_star_filled.svg",
                    width: 10,
                    height: 10,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    course.rating.toString(),
                    style: TextStyle(
                      color: const Color(0xFFFFFFFF),
                      fontFamily: "PoppinsRegular",
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            left: 24,
            right: 24,
            top: 20,
            bottom: 42,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${course.durationInMinutes} min",
                        style: TextStyle(
                          color: const Color(0xFFFFFFFF),
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0,
                        ),
                      ),
                      Text(
                        course.title,
                        style: TextStyle(
                          color: const Color(0xFFFFFFFF),
                          fontFamily: "PoppinsRegular",
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (showInstructorName)
                        Text(
                          "Instructor: ${course.instructorId.instructorName}",
                          style: TextStyle(
                            color: const Color(0xFFFFFFFF),
                            fontFamily: "PoppinsRegular",
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      Text(
                        "Enrolled: ${course.enrolledStudents}/${course.maxStudents}",
                        style: TextStyle(
                          color: const Color(0xFFFFFFFF),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  "₹ ${course.price.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: const Color(0xFFFFFFFF),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            left: 12,
            right: 12,
            bottom: 8,
            child: slideButton != null
                ? SizedBox(width: double.infinity, child: slideButton)
                : Row(
                    children: [
                      // like button or view button
                      if (leftWidget != null) leftWidget!,
                      if (leftWidget != null) const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: onEnrollPressed,
                          style: FilledButton.styleFrom(
                            foregroundColor: const Color(0xFFFFFFFF),
                            backgroundColor: const Color(secondaryColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            minimumSize: const Size(0, 30),
                            tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            "Enroll",
                            style: TextStyle(
                              fontFamily: "PoppinsRegular",
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Color _getLevelColor(CourseLevel level) {
    switch (level) {
      case CourseLevel.intermediate:
        return const Color(secondaryColor);
      case CourseLevel.advanced:
        return const Color(primaryColor).withAlpha(225);
      case CourseLevel.beginner:
        return const Color(activeColor);
    }
  }
}
