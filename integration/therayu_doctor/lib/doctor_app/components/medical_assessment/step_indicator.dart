import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

class StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final Function(int stepIndex)? onStepTapped;

  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.onStepTapped,
  });

  @override
  Widget build(BuildContext context) {
    final int totalSteps = this.totalSteps;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Stack(
        children: [
          // background line
          Positioned(
            top: 19,
            left: 20,
            right: 20,
            child: Container(height: 2, color: const Color(0x80A9A9A9)),
          ),
          // active line
          if (currentStep > 0)
            Positioned(
              top: 19,
              left: 20,
              width: _calculateProgressWidth(context, totalSteps),
              child: Container(height: 2, color: Color(accentYellow)),
            ),
          // step circles
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(totalSteps, (index) {
              final stepNumber = index + 1;
              final isActive = stepNumber <= currentStep;
              final isCurrent = stepNumber == currentStep;

              return GestureDetector(
                onTap: () => _onStepTapped(context, index, stepNumber),
                child: _buildStepCircle(
                  stepNumber: stepNumber,
                  isActive: isActive,
                  isCurrent: isCurrent,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCircle({
    required int stepNumber,
    required bool isActive,
    required bool isCurrent,
  }) {
    if (isCurrent) {
      // active step
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Color(0xffffffff),
          shape: BoxShape.circle,
          border: Border.all(color: Color(accentYellow), width: 1),
        ),
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(accentYellow),
            ),
            alignment: Alignment.center,
            child: Text(
              '$stepNumber',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ),
      );
    } else if (isActive) {
      // completed step
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(accentYellow),
        ),
        alignment: Alignment.center,
        child: Text(
          '$stepNumber',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 14,
          ),
        ),
      );
    } else {
      // inactive step
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xffd3d3d3),
        ),
        alignment: Alignment.center,
        child: Text(
          '$stepNumber',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 14,
          ),
        ),
      );
    }
  }

  double _calculateProgressWidth(BuildContext context, int totalSteps) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = 40.0;
    final availableWidth = screenWidth - horizontalPadding - 40.0;
    final stepWidth = availableWidth / (totalSteps - 1);
    return stepWidth * currentStep - stepWidth;
  }

  void _onStepTapped(BuildContext context, int stepIndex, int stepNumber) {
    if (stepIndex < currentStep && onStepTapped != null) {
      onStepTapped!(stepIndex);
    }
  }
}
