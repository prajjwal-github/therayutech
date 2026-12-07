import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class LabCategoryScreen extends StatelessWidget {
  const LabCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text(
          'Lab Tests',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select a Category',
              style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: Color(primaryColor),
              ),
            ),
            const SizedBox(height: 20),
            _CategoryCard(
              icon: _BloodTestIcon(),
              title: 'Blood Tests',
              subtitle: 'CBC, Lipid Panel, Thyroid & more',
              onTap: () => Navigator.pushNamed(
                context,
                'lab_list',
                arguments: {'category': 'blood_test', 'label': 'Blood Tests'},
              ),
            ),
            const SizedBox(height: 16),
            _CategoryCard(
              icon: _BodyScanIcon(),
              title: 'Full Body & Preventive Scans',
              subtitle: 'X-Ray, MRI, Ultrasound & health packages',
              onTap: () => Navigator.pushNamed(
                context,
                'lab_list',
                arguments: {
                  'category': 'body_scan',
                  'label': 'Full Body & Preventive Scans',
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(primaryColor).withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: const Color(secondaryColor).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(child: icon),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color(secondaryColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _BloodTestIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.water_drop, color: const Color(secondaryColor), size: 34),
        Positioned(
          bottom: 6,
          child: Icon(Icons.add, color: Colors.white, size: 14),
        ),
      ],
    );
  }
}

class _BodyScanIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.accessibility_new,
      color: const Color(secondaryColor),
      size: 36,
    );
  }
}
