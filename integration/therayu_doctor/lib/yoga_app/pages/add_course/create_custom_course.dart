import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/components/exercise_library/custom_form_field.dart';
import 'package:therayu_doctor/yoga_app/components/group_select_date.dart';
import 'package:therayu_doctor/yoga_app/components/personal_select_date.dart';
import 'package:therayu_doctor/yoga_app/components/price_trial_input.dart';

class CreateCustomCourse extends StatefulWidget {
  final bool isGroup; // true = Group, false = Personal

  const CreateCustomCourse({super.key, required this.isGroup});

  @override
  State<CreateCustomCourse> createState() => _CreateCustomCourseState();
}

void _showMediaOptions(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text("Upload Image"),
              onTap: () {
                Navigator.pop(ctx);
                // image picker
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text("Upload Video"),
              onTap: () {
                Navigator.pop(ctx);
                // video picker
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text("Add Link"),
              onTap: () {
                Navigator.pop(ctx);
                // link
              },
            ),
          ],
        ),
      );
    },
  );
}

class _CreateCustomCourseState extends State<CreateCustomCourse> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController trialController = TextEditingController();

  String selectedCategory = 'Select';
  String selectedLevel = 'Beginner';
  bool isRegular = true;

  @override
  Widget build(BuildContext context) {
    int selectedIndex = widget.isGroup ? 0 : 1;
    final options = ["Group", "Personal"];
    final categoryData = ["Yoga", "Pranayama", "Asana", "Meditation"];
    final levels = ["Beginner", "Intermediate", "Advanced"];
    final Bgcolors = [
      Colors.lightGreen.shade50,
      Colors.orange.shade50,
      Colors.pink.shade50,
    ];
    final Textcolors = [
      Color(0xfb0AB41E),
      Color(0xfbF2994A),
      Color(0xfbEB5757),
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Custom Courses",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade300, height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course Title
            CustomFormField(label: "Course Title", hint: "Enter Course Title"),
            SizedBox(height: 15),
            // Type of Course / Meditation
            Text(
              "Type of Meditation",
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            SizedBox(height: 5),
            Row(
              children: List.generate(options.length, (index) {
                final isSelected = selectedIndex == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      debugPrint('Pressed ${options[index]}');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      margin: EdgeInsets.only(right: index == 0 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Color(0xfb3FA5B1)
                            : Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          options[index],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Color(0xfb3FA5B1),
                            fontWeight: FontWeight.w400,
                            fontFamily: "Poppins",
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            // Category Dropdown
            Text(
              "Category",
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            const SizedBox(height: 5),
            DropdownButtonFormField(
              decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Color(0xfb8D75754D)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Color(0xfb3FA5B1)),
                ),
              ),
              hint: Text(
                "Select",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Poppins',
                  color: Color(0xfb939393),
                ),
              ),
              items: categoryData
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {},
            ),

            // Level
            SizedBox(height: 15),
            Text(
              "Level",
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: List.generate(levels.length, (index) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      debugPrint("Pressed ${levels[index]}");
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      margin: EdgeInsets.only(
                        right: index < levels.length - 1 ? 8 : 0,
                      ),
                      decoration: BoxDecoration(
                        color: Bgcolors[index],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Bgcolors[index]),
                      ),
                      child: Center(
                        child: Text(
                          levels[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: "Poppins",
                            color: Textcolors[index],
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            SizedBox(height: 15),

            // Cover Image (placeholder)
            Text(
              "Cover Image",
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            SizedBox(height: 5),
            GestureDetector(
              onTap: () => _showMediaOptions(context),
              child: Container(
                height: 39,
                width: 166,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      "Image",
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SvgPicture.asset(
                      "assets/icons/upload_filled.svg",
                      width: 30,
                      height: 30,
                    ),
                  ],
                ),
              ),
            ),

            // Description
            SizedBox(height: 15),
            CustomFormField(
              label: "Description",
              hint: "Enter detailed description",
              maxLines: 2,
            ),
            const SizedBox(height: 15),

            // Price
            // Extra field for Group only
            if (widget.isGroup) PriceAndTrialInput(showTrialField: true),

            // Extra field for Personal only
            if (!widget.isGroup) PriceAndTrialInput(showTrialField: false),

            const SizedBox(height: 22),

            // Session Schedule
            Text(
              "Session Schedule",
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            Row(
              children: [
                Radio<bool>(
                  value: true,
                  groupValue: isRegular,
                  activeColor: MaterialStateColor.resolveWith(
                    (states) => Colors.amber,
                  ),
                  onChanged: (val) => setState(() => isRegular = val!),
                ),
                const Text("Regular"),
                const SizedBox(width: 20),
                Radio<bool>(
                  value: false,
                  groupValue: isRegular,
                  activeColor: MaterialStateColor.resolveWith(
                    (states) => Colors.amber,
                  ),
                  onChanged: (val) => setState(() => isRegular = val!),
                ),
                const Text("Course"),
              ],
            ),
            const SizedBox(height: 15),

            // Extra section for Personal only
            if (widget.isGroup) GroupDateSection(),
            if (!widget.isGroup) PersonalDateSection(),

            const SizedBox(height: 30),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    label: const Text(
                      "PUBLISH COURSE",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        fontFamily: "Poppins",
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      // side: const BorderSide(color: Color(0xfb3FA5B1)),
                      // foregroundColor: Color(0xfb3FA5B1),
                      backgroundColor: Color(0xfb0A3547),
                      padding: const EdgeInsets.symmetric(vertical: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    label: const Text(
                      "SAVE AS DRAFT",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        fontFamily: "Poppins",
                        color: Color(0xfb0A3547),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.grey.shade400,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}
