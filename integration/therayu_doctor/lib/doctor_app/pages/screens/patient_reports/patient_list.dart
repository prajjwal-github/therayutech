import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/blocs/patients/patient_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/patients/patient_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/patients/patient_states.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/patient_model.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile.dart';
import 'package:therayu_doctor/utils/colors.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  TextEditingController searchController = TextEditingController();

  void _showDatePicker(BuildContext context) {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF35A5B1),
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8D8D8),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Sort By',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0A3547))),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['Name A–Z', 'Recent', 'Condition'].map((label) {
                return ChoiceChip(
                  label: Text(label),
                  selected: false,
                  onSelected: (_) => Navigator.pop(context),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Condition',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0A3547))),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['All', 'Physiotherapy', 'Ayurveda', 'Neurology', 'Orthopaedics'].map((label) {
                return FilterChip(
                  label: Text(label),
                  selected: false,
                  onSelected: (_) => Navigator.pop(context),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PatientBloc()..add(LoadAllPatients()),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: Colors.grey.shade300, height: 1),
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Color(0xFF5A5A5A),
              size: 14,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text(
            'Patient',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              letterSpacing: -0.32,
              color: Color(primaryColor),
            ),
          ),
          actions: [
            IconButton(
              icon: SvgPicture.asset(
                'assets/icons/yoga/patient_reports/calendar.svg',
                width: 18,
                height: 20,
              ),
              onPressed: () => _showDatePicker(context),
            ),
            IconButton(
              icon: SvgPicture.asset(
                'assets/icons/yoga/patient_reports/filters.svg',
                width: 18,
                height: 16,
              ),
              onPressed: () => _showFilterSheet(context),
            ),
          ],
        ),
        body: BlocBuilder<PatientBloc, PatientStates>(
          builder: (context, state) {
            if (state is PatientLoading) {
              return Center(child: CircularProgressIndicator());
            }
            if (state is PatientError) {
              return const Center(child: Text("Couldn't load patient list. Please try again."));
            }
            if (state is PatientLoaded) {
              if (state.allPatients.isEmpty) {
                return const Center(child: Text("No patients yet.", style: TextStyle(color: Colors.grey)));
              }
              return Container(
                color: Color(0xFFFFFFFF),
                child: Column(
                  children: [
                    // Search Bar
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) {
                            if(value.trim() == "") {
                              context.read<PatientBloc>().add(FilterPatients(tabIndex: state.selectedTab));
                            }
                            context.read<PatientBloc>().add(SearchPatientByQuery(searchQuery: value.trim()));
                          },
                          decoration: InputDecoration(
                            hintText: 'Search Patient by name/condition',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.grey.shade400,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Filter Tabs
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: 6,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              context,
                              'All Patients',
                              0,
                              state.selectedTab,
                            ),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                              context,
                              'New Patients',
                              1,
                              state.selectedTab,
                            ),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                              context,
                              'Existing Patients',
                              2,
                              state.selectedTab,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Patient List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.filteredPatients.length,
                        itemBuilder: (context, index) {
                          return _buildPatientCard(
                            state.filteredPatients[index],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }
            return SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    int index,
    int selectedTab,
  ) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () {
        context.read<PatientBloc>().add(FilterPatients(tabIndex: index));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.5, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00A8A8) : const Color(0xFFE8F5F5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            fontSize: 12,
            color: isSelected ? Color(0xffF5FBFB) : const Color(secondaryColor),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientCard(PatientModel patient) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: patient.imageUrl.isNotEmpty
                  ? NetworkImage(patient.imageUrl)
                  : null,
              child: patient.imageUrl.isEmpty
                  ? const Icon(Icons.person, size: 28, color: Colors.grey)
                  : null,
            ),
            title: Text(
              patient.patientName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.68,
                color: Color(primaryColor),
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '${patient.age}  •  ${patient.condition}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    letterSpacing: 0.68,
                    color: Color(0xff5A5A5A),
                  ),
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              final userId = int.tryParse(patient.id ?? '0') ?? 0;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PatientProfileScreen(userId: userId),
                ),
              );
            },
          ),
          if (patient.isNew)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFC107), Color(0xFFFFB300)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: const Text(
                  'NEW',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 8,
                    // letterSpacing: 0.5,
                    color: Color(0xffF5FBFB),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class Patient {
  final String name;
  final String id;
  final String age;
  final String condition;
  final bool isNew;
  final String imageUrl;

  Patient({
    required this.name,
    required this.id,
    required this.age,
    required this.condition,
    required this.isNew,
    required this.imageUrl,
  });
}
