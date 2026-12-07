import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/finance_page.dart';
import 'package:therayu_doctor/utils/colors.dart';

class TodayScheduleContainer extends StatelessWidget {
  final int total;
  final int completed;
  final int pending;
  final int cancelled;

  const TodayScheduleContainer({
    super.key,
    required this.total,
    required this.completed,
    required this.pending,
    required this.cancelled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Color(primaryColor).withAlpha(25),
            offset: const Offset(-3, 0),
            blurRadius: 18.7,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: const Color(primaryColor).withAlpha(25),
            offset: const Offset(3, 2),
            blurRadius: 18.2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Today's Schedule",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              color: Color(primaryColor),
            ),
          ),
          GridView.count(
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: 16),
            shrinkWrap: true,
            crossAxisCount: 2,
            crossAxisSpacing: 24,
            mainAxisSpacing: 8,
            childAspectRatio: 125 / 80,
            children: [
              CustAppointmentContainer(
                text1: '$total',
                text2: 'Total Appointments',
                color1: Color(0XFFE4FEFB),
                color2: Color(0XFF3FA5B1),
                iconImage: 'assets/icons/calendar_full_date.svg',
                width: 20,
                height: 20,
              ),
              CustAppointmentContainer(
                text1: '$completed',
                text2: 'Completed',
                iconImage: 'assets/icons/check_circle.svg',
                width: 20,
                height: 20,
                color1: Color(0XFFDCFFE9),
                color2: Color(0XFF22C55E),
              ),
              CustAppointmentContainer(
                text1: '$pending',
                text2: 'Pending',
                iconImage: 'assets/icons/clock.svg',
                width: 20,
                height: 20,
                color1: Color(0XFFFCF0CB),
                color2: Color(0XFFFFBB39),
              ),
              CustAppointmentContainer(
                text1: '$cancelled',
                text2: 'Canceled',
                iconImage: 'assets/icons/remove_circle.svg',
                width: 20,
                height: 20,
                color1: Color(0XFFFF2727).withValues(alpha: 0.1),
                color2: Color(0XFFFF2727),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
