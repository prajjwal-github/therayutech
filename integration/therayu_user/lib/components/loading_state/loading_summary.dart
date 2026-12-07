import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class LoadingSummary extends StatelessWidget {
  final int count;
  const LoadingSummary({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    List<double> width = [120, 172, 100, 80, 150];
    return ListView.separated(
      itemCount: count,
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return Row(
          children: [
            Container(
              height: 14,
              width: width[index] / 2,
              decoration: BoxDecoration(
                color: const Color(inactiveColor).withAlpha(40),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              height: 14,
              width: width[index],
              decoration: BoxDecoration(
                color: const Color(inactiveColor).withAlpha(40),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        );
      },
      separatorBuilder: (context, index) {
        return const SizedBox(height: 8);
      },
    );
  }
}
