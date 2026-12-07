import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class ProgressTrackingCard extends StatelessWidget {
  final String title;
  final String painLevel;
  final String mobilityPercent;
  final double mobilityValue;
  final Color painColor;
  final Color painBgColor;
  final Color painTextColor;
  final Color mobilityColor;
  final Color mobilityBgColor;
  final Color mobilityTextColor;
  final String? dateRange;
  final String? progressText;
  final String? functionalActivity;
  final String? focus;
  final String? improvement;

  const ProgressTrackingCard({
    super.key,
    required this.title,
    required this.painLevel,
    required this.mobilityPercent,
    required this.mobilityValue,
    required this.painColor,
    required this.painBgColor,
    required this.mobilityColor,
    required this.mobilityBgColor,
    this.dateRange,
    this.progressText,
    this.functionalActivity,
    this.focus,
    this.improvement,
    required this.painTextColor,
    required this.mobilityTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Poppins',
                  letterSpacing: 1,
                  fontSize: 14,
                  color: Color(0XFF0A3547),
                ),
              ),
              if (dateRange != null)
                Text(
                  dateRange!,
                  style: const TextStyle(
                    fontSize: 12,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w500,
                    color: Color(0XFF939393),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),

          // Pain Level & Mobility Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: _circularProgressBox(
                  label: "Pain Level",
                  value: painLevel,
                  progressColor: painColor,
                  backgroundColor: painBgColor,
                ),
              ),
              Expanded(
                child: _circularProgressBox(
                  label: "Mobility",
                  value: mobilityPercent,
                  progressColor: mobilityColor,
                  backgroundColor: mobilityBgColor,
                  percent: mobilityValue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Info Cards
          if (progressText != null) _infoCard("Progress", progressText!),
          if (functionalActivity != null)
            _infoCard("Functional Activity", functionalActivity!),
          if (focus != null) _infoCard("Focus", focus!),
          if (improvement != null) _infoCard("Improvement", improvement!),
        ],
      ),
    );
  }

  Widget _circularProgressBox({
    required String label,
    required String value,
    required Color progressColor,
    required Color backgroundColor,
    double? percent,
  }) {
    return Container(
      // width: 200,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 3)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircularPercentIndicator(
            radius: 32,
            lineWidth: 6.0,
            percent: percent ?? 0.5,
            animation: true,
            center: Text(
              value,
              style: GoogleFonts.lato(fontSize: 12,letterSpacing: -0.4, fontWeight: FontWeight.w400, color: Color(0XFF0A3547)),
            ),
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: progressColor,
            backgroundColor: backgroundColor,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 16,
                letterSpacing: 0.1,
                color: label == "Pain Level" ? painTextColor : mobilityTextColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String heading, String detail) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 7),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)],
      ),
      child: RichText(
        text: TextSpan(
          text: "$heading: ",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.68,
            fontFamily: 'Poppins',
            color: Color(0XFF0A3547),
            fontSize: 13,
          ),
          children: [
            TextSpan(
              text: detail,
              style: const TextStyle(fontSize:13,fontFamily: 'Poppins',letterSpacing: 0.68,color: Color(0XFF5A5A5A),fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
