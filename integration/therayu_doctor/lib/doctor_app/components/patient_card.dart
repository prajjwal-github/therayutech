import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class PatientDetailsCard extends StatelessWidget {
  final String patientName;
  final String patientNumber;
  final String weight;
  final int age;
  final String gender;
  final String patientId;
  final String condition;
  final String lastVisit;
  final String? profileImageUrl;

  const PatientDetailsCard({
    super.key,
    required this.patientName,
    required this.patientNumber,
    required this.weight,
    required this.age,
    required this.gender,
    required this.patientId,
    required this.condition,
    required this.lastVisit,
    this.profileImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 26, right: 31, top: 12, bottom: 18),
      decoration: BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          // profile image, name and patient demographics
          Row(
            children: [
              // profile image
              CircleAvatar(
                radius: 35,
                backgroundColor: Colors.grey[300],
                backgroundImage: profileImageUrl != null
                    ? (profileImageUrl!.startsWith('http')
                              ? NetworkImage(profileImageUrl!)
                              : AssetImage(profileImageUrl!))
                          as ImageProvider
                    : null,

                child: profileImageUrl == null
                    ? Icon(Icons.person, size: 40, color: Colors.grey[600])
                    : null,
              ),
              const SizedBox(width: 16),

              //patiient name and demographics
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //name and patient number
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            patientName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(primaryColor),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          patientNumber,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFB0B0B0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    //patient demographics
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Text(
                            weight,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF555454),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '•',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(primaryColor),
                              ),
                            ),
                          ),
                          Text(
                            "$age yrs",
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF555454),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '•',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(primaryColor),
                              ),
                            ),
                          ),
                          Text(
                            gender,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF555454),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          //patient details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDetailItem(
                svgAsset: Profile.patientId,
                iconColor: const Color(secondaryColor),
                title: 'Patient ID',
                value: patientId,
                // icon_width: 18,
                // icon_height: 11.35,
              ),
              _buildDivider(),
              _buildDetailItem(
                svgAsset: Profile.condition,
                iconColor: const Color(secondaryColor),
                title: 'Condition',
                value: condition,
                // icon_width: 15.75,
                // icon_height: 13.13,
              ),
              _buildDivider(),
              _buildDetailItem(
                svgAsset: Profile.lastVisit,
                iconColor: const Color(secondaryColor),
                title: 'Last Visit',
                value: lastVisit,
                // icon_width: 12,
                // icon_height: 13.5,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required String svgAsset,
    required Color iconColor,
    required String title,
    required String value,
    // required double icon_width,
    // required double icon_height,
  }) {
    return Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: SvgPicture.asset(svgAsset, color: iconColor),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: Color(0xFF939393),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 2,
      color: Color(0xFFD9D9D9),
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}
