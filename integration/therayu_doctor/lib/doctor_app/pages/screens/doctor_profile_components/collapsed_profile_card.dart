import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../components/custom_clipper.dart';

class CollapsedProfileCard extends StatelessWidget {
  final String name;
  final String profilePicUrl;

  const CollapsedProfileCard({
    super.key,
    required this.name,
    this.profilePicUrl = '',
  });

  @override
  Widget build(BuildContext context) {
    final ImageProvider avatarImage = profilePicUrl.isNotEmpty
        ? NetworkImage(profilePicUrl)
        : const AssetImage('assets/images/dr_profile_image2.png')
            as ImageProvider;

    return Container(
      color: Colors.white,
      child: ClipPath(
        clipper: SemiCircleClipper2(),
        child: Container(
          padding: EdgeInsets.only(bottom: 65),
          height: 300,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0XFF3FA5B1), Color(0XFF6BBBCD)],
              begin: Alignment.center,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(right: 20, left: 50),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    name.isNotEmpty ? name : 'Doctor',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      width: 16.29,
                      height: 20,
                      'assets/icons/bell.svg',
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: avatarImage,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
