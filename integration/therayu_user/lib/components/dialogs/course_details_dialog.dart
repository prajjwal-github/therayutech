import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/models/course_overview_model.dart';
import 'package:therayu_user/screens/book_appointment_screen.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/enums.dart';

class CourseDetailsDialog extends StatelessWidget {
  final CourseModel course;

  const CourseDetailsDialog({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 60),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _header(context),
          const SizedBox(height: 16),
          Expanded(child: _content()),
          const SizedBox(height: 16),
          _enrollButton(context),
        ],
      ),
    );
  }

  /// ---------------- HEADER ----------------
  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Course Details",
              style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.32,
                color: Color(primaryColor),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset(
                'assets/icons/calendar_outlined.svg',
                height: 20,
                width: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                "assets/images/bhramari_image.png",
                height: 143,
                width: 113,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.32,
                      color: Color(primaryColor),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        "By ${course.instructorId.instructorName}",
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.32,
                          color: Color(primaryColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Paid",
                        style: TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                          color: Color(0xFF20C118),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// ---------------- BODY ----------------
  Widget _content() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.description,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Course Overview",
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.32,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 12),
          ...course.overview.map(_overviewItem),
        ],
      ),
    );
  }

  Widget _overviewItem(CourseOverviewModel item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(primaryColor).withAlpha(20),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, 4),
                  blurRadius: 4,
                  spreadRadius: 0,
                  color: const Color(0xFF000000).withAlpha(25),
                ),
              ],
            ),
            child: const Icon(Icons.sports_gymnastics, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.exerciseName,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.32,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${item.durationInMinutes} mins  •  ${item.exerciseLevel.displayName}",
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.32,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------- ENROLL BUTTON ----------------
  Widget _enrollButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: course.isFull
            ? null
            : () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookAppointmentScreen(),
                ),
              ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(secondaryColor),
          foregroundColor: const Color(0xFFFFFFFF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          course.isFull ? "Fully Booked" : "Enroll  •  ₹ ${course.price}",
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.32,
          ),
        ),
      ),
    );
  }
}
