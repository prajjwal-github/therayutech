import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

class YogaStudentListScreen extends StatefulWidget {
  const YogaStudentListScreen({super.key});

  @override
  State<YogaStudentListScreen> createState() => _YogaStudentListScreenState();
}

class _YogaStudentListScreenState extends State<YogaStudentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _search = '';

  // Placeholder data until API is wired
  static const List<Map<String, dynamic>> _mockStudents = [
    {
      'userId': 1,
      'name': 'Priya Sharma',
      'patientId': 'TH-10023',
      'location': 'Mumbai',
      'condition': 'Lower Back Pain',
      'nextSession': 'Tomorrow, 10:00 AM',
    },
    {
      'userId': 2,
      'name': 'Rajesh Kumar',
      'patientId': 'TH-10045',
      'location': 'Pune',
      'condition': 'Knee Pain',
      'nextSession': 'Mon, 09:00 AM',
    },
    {
      'userId': 3,
      'name': 'Anjali Mehta',
      'patientId': 'TH-10067',
      'location': 'Nashik',
      'condition': 'Shoulder Stiffness',
      'nextSession': 'Wed, 11:30 AM',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _mockStudents.where((s) {
      final q = _search.toLowerCase();
      return q.isEmpty ||
          (s['name'] as String).toLowerCase().contains(q) ||
          (s['patientId'] as String).toLowerCase().contains(q) ||
          (s['condition'] as String).toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(context),
          _buildSearchBar(),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No students found',
                      style: TextStyle(
                        color: Colors.grey,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        _buildStudentCard(context, filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(secondaryColor), Color(0xFF6BBBCD)],
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16,
        right: 16,
        bottom: 16,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          const Text(
            'My Students',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const Spacer(),
          Text(
            '${_mockStudents.length} students',
            style: const TextStyle(
              color: Colors.white70,
              fontFamily: 'Poppins',
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(
          hintText: 'Search by name, ID or condition...',
          hintStyle: const TextStyle(
            color: Colors.grey,
            fontFamily: 'Poppins',
            fontSize: 13,
          ),
          prefixIcon:
              const Icon(Icons.search, color: Color(secondaryColor)),
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildStudentCard(
      BuildContext context, Map<String, dynamic> student) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          'yoga_student_medical_details',
          arguments: {
            'userId': student['userId'],
            'studentName': student['name'],
            'location': student['location'],
            'patientId': student['patientId'],
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFE0F2F1),
                child: Text(
                  (student['name'] as String).isNotEmpty
                      ? (student['name'] as String)[0]
                      : '?',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Color(secondaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student['name'] as String,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF0A3547),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${student['patientId']} • ${student['location']}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2F1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            student['condition'] as String,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: Color(secondaryColor),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.chevron_right,
                    color: Color(secondaryColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    student['nextSession'] as String,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
