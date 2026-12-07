import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:therayu_doctor/yoga_app/pages/live_course/course_live.dart';

class CourseDashboard extends StatelessWidget {
  const CourseDashboard({super.key});

  final List<String> audienceNames = const [
    'Jack Doe',
    'Linda Rogger',
    'Cris Greg',
    'Wendy Steven',
    'Meera Joe',
    'Raya Doe',
    'John Milton',
    'Asha Smith',
    'Kiran Doe',
    'Olivia Doe',
    'Ben Doe',
    'Sara Doe',
    'Leo Doe',
  ];

  static const int maxGridSlots = 8;

  @override
  Widget build(BuildContext context) {
    final _AudienceGridConfig gridConfig = _computeAudienceGridConfig(
      audienceNames,
    );
    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
          onPressed: () {},
        ),
        title: const Text('', style: TextStyle(color: Colors.black)),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // host card
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0C3C54),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    opacity: const AlwaysStoppedAnimation(0.1),
                    LiveCourse.courseBgPattern,
                    fit: BoxFit.cover,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // host info + live badge
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 42,
                                  backgroundColor: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.all(1),
                                    child: Image.asset(
                                      "assets/images/patient_profile/Ellipse82.png",
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.white,
                                    child: SvgPicture.asset(
                                      LiveCourse.hostMuteIcon,
                                      height: 24,
                                      width: 24,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Spacer(),
                        // live badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '• Live',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Jack Doe (HOST)',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Yoga for Lower Back Pain',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'This course is designed to relieve tension, improve flexibility, and strengthen the muscles around the lower back using therapeutic yoga techniques.',
                      style: TextStyle(
                        fontFamily: "Poppins",
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        courseInfoChip("20", LiveCourse.audienceIcon),
                        SizedBox(width: 12),
                        courseInfoChip("7:30 - 8:30 AM", LiveCourse.clockIcon),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          // audience section
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Audience',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),

                  GridView.builder(
                    itemCount: gridConfig.itemCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 125,
                          childAspectRatio: 1.2,
                          mainAxisSpacing: 6.0,
                          crossAxisSpacing: 2.0,
                        ),
                    itemBuilder: (context, index) {
                      if (gridConfig.showMoreTile &&
                          index == gridConfig.moreTileIndex) {
                        return _moreAvatar(gridConfig.remainingCount);
                      }
                      final int nameIndex = index;
                      return audienceAvatar(
                        gridConfig.visibleNames[nameIndex],
                        LiveCourse.audienceMuteIcon,
                      );
                    },
                  ),
                  Spacer(),

                  // start session button
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3FA5B1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => YogaLiveConsultation(
                              audienceData: audienceNames,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Start Session',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _AudienceGridConfig _computeAudienceGridConfig(List<String> names) {
    if (names.length <= maxGridSlots) {
      return _AudienceGridConfig(
        visibleNames: names,
        showMoreTile: false,
        itemCount: names.length,
        moreTileIndex: -1,
        remainingCount: 0,
      );
    } else {
      // show maxGridSlots-1 avatars and a more tile
      final int remaining = names.length - (maxGridSlots - 1);
      return _AudienceGridConfig(
        visibleNames: names.sublist(0, maxGridSlots - 1),
        showMoreTile: true,
        itemCount: maxGridSlots,
        moreTileIndex: maxGridSlots - 1,
        remainingCount: remaining,
      );
    }
  }

  // reusable audience avatar widget
  Widget audienceAvatar(String name, String mutedIcon) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundImage: AssetImage(Profile.profile1),
            ),
            Positioned(
              bottom: -2,
              right: -2,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: Colors.white,
                child: SvgPicture.asset(mutedIcon, width: 28, height: 28),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          name,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xfb093547),
          ),
        ),
      ],
    );
  }
}

Widget _moreAvatar(int remaining) {
  return Column(
    children: [
      CircleAvatar(
        radius: 38,
        backgroundColor: Colors.grey.shade200,
        child: Text(
          "+$remaining more",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0C3C54),
          ),
        ),
      ),
    ],
  );
}

class _AudienceGridConfig {
  final List<String> visibleNames;
  final bool showMoreTile;
  final int itemCount;
  final int moreTileIndex;
  final int remainingCount;
  _AudienceGridConfig({
    required this.visibleNames,
    required this.showMoreTile,
    required this.itemCount,
    required this.moreTileIndex,
    required this.remainingCount,
  });
}

Widget courseInfoChip(String text, String icon) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        SizedBox(width: 18, height: 18, child: SvgPicture.asset(icon)),
        SizedBox(width: 6),
        Text(text, style: TextStyle(color: Colors.black)),
      ],
    ),
  );
}
