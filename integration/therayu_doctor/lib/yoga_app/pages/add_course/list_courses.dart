import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_library_meditation.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:therayu_doctor/yoga_app/components/course_card.dart';
import 'package:therayu_doctor/yoga_app/pages/add_course/create_custom_course.dart';

class CourseLibrary extends StatefulWidget {
  final Set<String> selectedExerciseIndices;
  const CourseLibrary({super.key, required this.selectedExerciseIndices});

  @override
  State<CourseLibrary> createState() => _CourseLibraryState();
}

class _CourseLibraryState extends State<CourseLibrary> {
  int selectedChipIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Courses",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(
            icon: SvgPicture.asset('assets/icons/filter_filled.svg'),
            onPressed: () {},
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (selectedChipIndex == 0) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreateCustomCourse(isGroup: true),
              ),
            );
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreateCustomCourse(isGroup: false),
              ),
            );
          }
        },
        backgroundColor: Color(0xfbF8B22D),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              children: [
                Expanded(
                  child: EqualWidthChip(
                    label: "Group",
                    selected: selectedChipIndex == 0,
                    onTap: () {
                      setState(() {
                        selectedChipIndex = 0;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: EqualWidthChip(
                    label: "Personal",
                    selected: selectedChipIndex == 1,
                    onTap: () {
                      setState(() {
                        selectedChipIndex = 1;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: selectedChipIndex == 0
                ? _buildGroupCourses()
                : _buildPersonalCourses(),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupCourses() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 2.2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return CourseCard(
          title: "Power Core Challenge",
          instructor: "Chris Doe",
          date: "Monday, July 15",
          timing: "07:30 - 8:30 AM",
          price: "599.00",
          level: "Intermediate",
          enrolled: "35 / 50",
          rating: "4.8",
          imageUrl: ExerciseLibrary.exerciseLibraryBg,
        );
      },
    );
  }

  Widget _buildPersonalCourses() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 2.2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return CourseCard(
          title: "Morning Yoga Flow",
          instructor: "Emily Roe",
          date: "Tuesday, July 16",
          timing: "07:30 - 8:30 AM",
          price: "499.00",
          level: "Beginner",
          enrolled: "20 / 30",
          rating: "4.9",
          imageUrl: ExerciseLibrary.exerciseLibraryBg,
        );
      },
    );
  }
}
