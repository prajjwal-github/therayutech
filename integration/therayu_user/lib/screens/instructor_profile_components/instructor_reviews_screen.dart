import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/components/loading_state/loading_reviews_state.dart';
import 'package:therayu_user/models/review_model.dart';
import 'package:therayu_user/utils/colors.dart';

class InstructorReviewsScreen extends StatelessWidget {
  final List<ReviewModel>? reviews;
  final bool isLoading;
  const InstructorReviewsScreen({
    super.key,
    this.reviews,
    this.isLoading = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) return LoadingReviewsState();
    if (reviews == null || reviews!.isEmpty) {
      return const Center(
        child: Text(
          'No reviews yet',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemCount: reviews!.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _InstructorReviewCard(review: reviews![index]),
      ),
    );
  }
}

class _InstructorReviewCard extends StatelessWidget {
  final ReviewModel review;
  const _InstructorReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 18,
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
                fontFamily: 'PoppinsRegular',
                color: Color(primaryColor),
                fontSize: 15,
                fontWeight: FontWeight.w500,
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
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            color: Color(primaryColor),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          children: [
                            _StarRow(rating: review.rating),
                            const SizedBox(width: 6),
                            Text(
                              review.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                color: Color(primaryColor),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  review.comment,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    color: Color(0xFF5A5A5A),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  final double rating;
  const _StarRow({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) {
          return SvgPicture.asset(
            'assets/icons/instructor_profile_icons/rating_star_filled.svg',
            height: 12, width: 12,
          );
        } else if (i < rating) {
          return SvgPicture.asset(
            'assets/icons/rating_star_half.svg',
            height: 12, width: 12,
          );
        } else {
          return SvgPicture.asset(
            'assets/icons/rating_star_outlined.svg',
            height: 12, width: 12,
          );
        }
      }),
    );
  }
}
