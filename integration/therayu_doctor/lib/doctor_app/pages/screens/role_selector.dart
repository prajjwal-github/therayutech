import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RoleSelector extends StatefulWidget {
  const RoleSelector({super.key});

  @override
  State<RoleSelector> createState() => _RoleSelectorState();
}

class _RoleSelectorState extends State<RoleSelector> {
  String role = "DOCTOR";
  List<Role> roles = [
    Role(
      imgPath: "assets/images/role_selector/physio_and_ayurveda.png",
      title: "Physiotherapy & Ayurveda",
      subTitle: "Holistic care and recovery support.",
      value: "DOCTOR",
    ),
    Role(
      imgPath: "assets/images/role_selector/yoga_instructor.png",
      title: "Yoga Instructor",
      subTitle: "Yoga training & mindfulness guidance.",
      value: "INSTRUCTOR",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
      child: Column(
        spacing: 45,
        children: [
          // Header
          Container(
            width: double.maxFinite,
            height: 265,
            padding: EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Color.fromRGBO(63, 165, 177, 0.24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "What Type of Role Best Fits You?",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 24,
                    height: 35 / 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.32,
                  ),
                ),
                Text(
                  "Please Select One from the Options Provided Below",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.32,
                    color: Color(0xFF939393),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              spacing: 45,
              children: [
                // Roles
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    spacing: 20,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: roles.map((currentRole) {
                      return GestureDetector(
                        onTap: () {
                          if (currentRole.value == 'INSTRUCTOR') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Yoga Instructor — Coming Soon!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                            return;
                          }
                          setState(() {
                            role = currentRole.value;
                          });
                        },
                        child: roleCard(
                          imagePath: currentRole.imgPath,
                          title: currentRole.title,
                          subTitle: currentRole.subTitle,
                          isSelected: role == currentRole.value,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    if (role == 'INSTRUCTOR') {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Yoga Instructor — Coming Soon!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
                    final FlutterSecureStorage storage =
                        const FlutterSecureStorage();

                    try {
                      await storage.write(key: 'role', value: role);
                      if (context.mounted) {
                        Navigator.pushNamed(context, 'login');
                      }
                    } catch (e) {
                      debugPrint('Error saving role: $e');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Couldn't save selection. Please try again.")),
                        );
                      }
                    }
                  },
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      color: Color(0xFF0A3547),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 20,
                      children: [
                        Text(
                          "Continue",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 21,
                            height: 35 / 21,
                            letterSpacing: -0.32,
                          ),
                        ),
                        Icon(Icons.arrow_forward_outlined, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

Widget roleCard({
  required String imagePath,
  required String title,
  required String subTitle,
  required bool isSelected,
}) {
  return Container(
    width: 140,
    padding: EdgeInsets.only(top: 15, bottom: 20, left: 10, right: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: isSelected ? Color(0xFF3FA5B1) : Color(0xFFFFFFFF),
      boxShadow: [
        BoxShadow(
          offset: Offset(0, 3),
          blurRadius: 18,
          spreadRadius: 0,
          color: Color(0x15000000),
        ),
      ],
    ),
    child: Column(
      spacing: 12,
      children: [
        // SvgPicture.asset(imagePath, width: 50, height: 50),
        Image(
          image: AssetImage(imagePath),
          color: isSelected ? Color(0xFFFFFFFF) : Color(0xFF0A3547),
          colorBlendMode: BlendMode.srcIn,
        ),
        Column(
          spacing: 20,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
                color: isSelected ? Color(0xFFFFFFFF) : Color(0xFF0A3547),
              ),
            ),
            Text(
              subTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.32,
                color: isSelected ? Color(0xFFFFFFFF) : Color(0xFF939393),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class Role {
  String imgPath;
  String title;
  String subTitle;
  String value;

  Role({
    required this.imgPath,
    required this.title,
    required this.subTitle,
    required this.value,
  });
}
