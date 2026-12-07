import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TreatmentPlan extends StatelessWidget {
  const TreatmentPlan({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, String> phaseDetails = {
      "goal": "Pain reduction, mobility improvement",
    };

    final Map<String, String> dates = {"start": "21 May", "end": "30 May 2025"};

    final List<Map<String, dynamic>> exerciseList = [
      {
        "name": "Neck Flexion Stretch",
        "duration": 10,
        "reps": 3,
        "imageUrl": Profile.exerciseImg,
      },
      {
        "name": "Neck Flexion Stretch",
        "duration": 10,
        "reps": 3,
        "imageUrl": Profile.exerciseImg,
      },
    ];

    return Container(
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(left: 20, top: 344),
              width: double.infinity,
              alignment: Alignment.centerLeft,
              child: const Text(
                "Exercise & Treatment Analysis",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  height: 15 / 18,
                  letterSpacing: 1.0,
                  color: Color(0xFF0A3547),
                ),
              ),
            ),

            const SizedBox(height: 8),

            Container(
              margin: const EdgeInsets.only(left: 20),
              width: 353,
              height: 47,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x170A3547),
                    blurRadius: 18,
                    offset: const Offset(0, 3),
                    spreadRadius: 0,
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(14, 9, 16, 8),
              child: SizedBox(
                width: 323,
                height: 30,
                child: RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: "Phase 1 Goal : ",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          height: 15 / 14,
                          letterSpacing: 1.0,
                          color: Color(0xFF0A3547),
                        ),
                      ),
                      TextSpan(
                        text: phaseDetails["goal"] ?? "",
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          height: 15 / 14,
                          letterSpacing: 1.0,
                          color: Color(0xFF555454),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 7),

            Container(
              margin: const EdgeInsets.only(left: 20),
              width: 353,
              height: 31,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x170A3547),
                    blurRadius: 18,
                    offset: const Offset(0, 3),
                    spreadRadius: 0,
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
              child: SizedBox(
                width: 323,
                height: 15,
                child: RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: "Timeline : ",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          height: 15 / 14,
                          letterSpacing: 1.0,
                          color: Color(0xFF0A3547),
                        ),
                      ),
                      TextSpan(
                        text: "${dates["start"] ?? ""} - ${dates["end"] ?? ""}",
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          height: 15 / 14,
                          letterSpacing: 1.0,
                          color: Color(0xFF555454),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 7),

            Container(
              margin: const EdgeInsets.only(left: 20),
              width: 353,
              height: 169,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x170A3547),
                    blurRadius: 18,
                    offset: const Offset(0, 3),
                    spreadRadius: 0,
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(15, 13, 15, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Exercises Alloted :",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Color(0xFF0A3547),
                        ),
                      ),
                      Container(
                        child: GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Edit exercises — coming soon')),
                            );
                          },
                          child: SvgPicture.asset(
                            Profile.edit,
                            width: 17.41,
                            height: 17.41,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Expanded(
                    child: ListView.separated(
                      itemCount: exerciseList.length,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = exerciseList[index];
                        return SizedBox(
                          width: 224,
                          height: 53,
                          child: Row(
                            children: [
                              // Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  item['imageUrl'],
                                  width: 55,
                                  height: 55,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Content
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 11),
                                  SizedBox(
                                    width: 161,
                                    height: 15,
                                    child: Text(
                                      item['name'],
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: Color(0xFF0A3547),
                                        letterSpacing: -0.6,
                                        height: 17 / 14,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        Profile.clock,
                                        width: 13,
                                        height: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${item['duration']} Mins',
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w300,
                                          fontSize: 12,
                                          color: Color(0xFF555454),
                                          height: 1,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SvgPicture.asset(
                                        Profile.fire,
                                        width: 13,
                                        height: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${item['reps']} Reps',
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w300,
                                          fontSize: 12,
                                          color: Color(0xFF555454),
                                          height: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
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
