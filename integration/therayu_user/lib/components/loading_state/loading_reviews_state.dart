import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class LoadingReviewsState extends StatelessWidget {
  const LoadingReviewsState({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 3,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemBuilder: (context, index) {
        return Container(
          height: 136,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(inactiveColor).withAlpha(40),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      },
    );
  }
}
