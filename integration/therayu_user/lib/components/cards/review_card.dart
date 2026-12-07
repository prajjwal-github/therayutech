import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/models/responses/doctor_profile_response_model.dart';
import 'package:therayu_user/utils/colors.dart';

class ReviewCard extends StatelessWidget {
  final ReviewModel review;
  const ReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(0xFF000000).withAlpha(25),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: const Color(0xFFD9D9D9),
            child: Text(
              // Guard against an empty name so `[0]` can't throw (RangeError
              // would blank the card in a release build).
              (review.userName.isNotEmpty ? review.userName[0] : '?')
                  .toUpperCase(),
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 15,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.32,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.userName,
                          style: TextStyle(
                            fontFamily: "PoppinsRegular",
                            color: Color(primaryColor),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.32,
                          ),
                        ),
                        Row(
                          children: [
                            _buildRatingSection(review.rating),
                            const SizedBox(width: 6),
                            Text(
                              review.rating.toString(),
                              style: const TextStyle(
                                fontFamily: "PoppinsRegular",
                                color: Color(primaryColor),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.32,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Text(
                    //   _formatDate(review.createdAt),
                    //   style: const TextStyle(
                    //     fontFamily: "PoppinsRegular",
                    //     color: Color(0xFF5A5A5A),
                    //     fontSize: 12,
                    //     fontWeight: FontWeight.w400,
                    //     letterSpacing: -0.32,
                    //   ),
                    // ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  review.comment,
                  style: const TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Color(0xFF5A5A5A),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return '1 day ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(dateTime);
    }
  }

  Widget _buildRatingSection(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return SvgPicture.asset(
            'assets/icons/instructor_profile_icons/rating_star_filled.svg',
            height: 12,
            width: 12,
          );
        } else if (index < rating) {
          return SvgPicture.asset(
            'assets/icons/rating_star_half.svg',
            height: 12,
            width: 12,
          );
        } else {
          return SvgPicture.asset(
            'assets/icons/rating_star_outlined.svg',
            height: 12,
            width: 12,
          );
        }
      }),
    );
  }
}
