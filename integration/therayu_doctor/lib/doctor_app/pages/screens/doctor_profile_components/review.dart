import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_state.dart';
import 'package:therayu_doctor/doctor_app/models/review_model.dart';
import 'package:therayu_doctor/utils/colors.dart';

class Review extends StatelessWidget {
  const Review({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReviewBloc, ReviewState>(
      builder: (context, state) {
        if (state is ReviewError) {
          return const Center(child: Text("Couldn't load reviews. Please try again."));
        }
        if (state is ReviewLoading) {
          return Center(child: CircularProgressIndicator());
        }
        if (state is ReviewLoaded) {
          if (state.feedBack.content.isEmpty) {
            return const Center(child: Text("No reviews yet.", style: TextStyle(color: Colors.grey)));
          }
          final double avgRating = state.feedBack.content
                  .map((r) => r.rating)
                  .reduce((a, b) => a + b) /
              state.feedBack.content.length;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildRatingSection(avgRating),
                    const SizedBox(width: 8),
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFFFBB39),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      ' (${state.feedBack.totalElements})',
                      style: const TextStyle(
                          fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: state.feedBack.content.length,
                  itemBuilder: (context, index) {
                    final review = state.feedBack.content[index];
                    return _buildReviewCard(review: review);
                  },
                ),
              ],
            ),
          );
        }
        return SizedBox.shrink();
      },
    );
  }
}

Widget _buildReviewCard({required ReviewModel review}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0A3547).withValues(alpha: 0.10),
          blurRadius: 18.7,
          offset: const Offset(-3, 0),
        ),
        BoxShadow(
          color: const Color(0xFF0A3547).withValues(alpha: 0.075),
          blurRadius: 18.2,
          offset: const Offset(3, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // profile + name + review text
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: review.profilePicture.isNotEmpty
                  ? NetworkImage(review.profilePicture)
                  : const AssetImage(
                      "assets/images/patient_profile/review_girl.png",
                    ) as ImageProvider,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        review.userName,
                        style: const TextStyle(
                          color: Color(primaryColor),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                      if (review.age != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '· ${review.age} yrs',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    review.comment,
                    style: const TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(primaryColor),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // stars + rating text
        Row(
          children: [
            _buildRatingSection(review.rating),
            const SizedBox(width: 6),
            Text(
              "${review.rating} rating",
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFFFFBB39),
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _buildRatingSection(double rating) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 2,
    children: List.generate(5, (index) {
      if (index < rating.floor()) {
        return Icon(Icons.star_rounded, color: Color(0xFFFFBB39), size: 16);
      } else if (index < rating) {
        return Icon(
          Icons.star_half_rounded,
          color: Color(0xFFFFBB39),
          size: 16,
        );
      } else {
        return Icon(
          Icons.star_outline_rounded,
          color: Color(0xFFFFBB39),
          size: 16,
        );
      }
    }),
  );
}
