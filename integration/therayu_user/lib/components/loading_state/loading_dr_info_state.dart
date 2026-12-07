import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class LoadingDrInfoState extends StatelessWidget {
  const LoadingDrInfoState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: const Color(inactiveColor).withAlpha(40),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
