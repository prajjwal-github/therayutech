import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/reports/reports_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/reports/reports_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/reports/reports_state.dart';
import 'package:therayu_doctor/doctor_app/models/report_document_model.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class PatientsReportScreen extends StatelessWidget {
  const PatientsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsBloc()..add(LoadReports()),
      child: const _ReportScreenBody(),
    );
  }
}

class _ReportScreenBody extends StatefulWidget {
  const _ReportScreenBody();

  @override
  State<_ReportScreenBody> createState() => _ReportScreenBodyState();
}

class _ReportScreenBodyState extends State<_ReportScreenBody> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade300, height: 1),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF5A5A5A), size: 14),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Patients Report',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            letterSpacing: -0.32,
            color: Color(primaryColor),
          ),
        ),
      ),
      body: BlocBuilder<ReportsBloc, ReportsState>(
        builder: (context, state) {
          if (state is ReportsLoading || state is ReportsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ReportsError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Couldn't load reports. Please try again.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<ReportsBloc>().add(LoadReports()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is ReportsLoaded) {
            return Column(
              children: [
                // Search
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F9FB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => context
                          .read<ReportsBloc>()
                          .add(SearchReports(v.trim())),
                      decoration: InputDecoration(
                        hintText: 'Search by patient or report type',
                        hintStyle: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.grey.shade400,
                          fontSize: 14,
                        ),
                        prefixIcon:
                            Icon(Icons.search, color: Colors.grey.shade400),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),

                // Filter tabs
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.only(
                      left: 20, right: 20, bottom: 0),
                  child: Row(
                    children: [
                      _FilterTab(
                          label: 'All reports',
                          index: 0,
                          selected: state.selectedTab),
                      const SizedBox(width: 24),
                      _FilterTab(
                          label: 'Unseen',
                          index: 1,
                          selected: state.selectedTab),
                      const SizedBox(width: 24),
                      _FilterTab(
                          label: 'Seen',
                          index: 2,
                          selected: state.selectedTab),
                    ],
                  ),
                ),

                // List
                Expanded(
                  child: state.filteredReports.isEmpty
                      ? const Center(
                          child: Text(
                            'No reports found',
                            style: TextStyle(
                                color: Colors.grey, fontFamily: 'Poppins'),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          itemCount: state.filteredReports.length,
                          itemBuilder: (context, index) {
                            return _ReportCard(
                                report: state.filteredReports[index]);
                          },
                        ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final int index;
  final int selected;

  const _FilterTab(
      {required this.label, required this.index, required this.selected});

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == index;
    return GestureDetector(
      onTap: () =>
          context.read<ReportsBloc>().add(FilterReports(index)),
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? const Color(secondaryColor)
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: isSelected
                ? const Color(primaryColor)
                : const Color(0xff8B919E),
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final ReportDocumentModel report;

  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x170A3547),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient avatar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: report.patientProfilePicUrl != null &&
                      report.patientProfilePicUrl!.startsWith('http')
                  ? Image.network(
                      report.patientProfilePicUrl!,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _avatarFallback(),
                    )
                  : _avatarFallback(),
            ),
            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + verified badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${report.patientName}  |  ID: ${report.patientId}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Color(primaryColor),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (report.verifiedByDoctor)
                        const Icon(Icons.verified,
                            size: 16, color: Color(secondaryColor)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    report.displayType,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: Color(0xff5A5A5A),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (report.documentCategory != null)
                    Text(
                      report.documentCategory!,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xff939393),
                      ),
                    ),
                  const SizedBox(height: 10),

                  // Action buttons
                  Row(
                    children: [
                      Flexible(
                        flex: 4,
                        child: SizedBox(
                          height: 32,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PatientProfileScreen(
                                      userId: report.patientId),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: Color(0xff4B5563)),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8),
                            ),
                            child: const Text(
                              'Profile',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: Color(primaryColor),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 6,
                        child: SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: () =>
                                _openDocument(context, report),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(secondaryColor),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(8)),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8),
                            ),
                            child: const Text(
                              'Report review',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarFallback() {
    return Container(
      width: 70,
      height: 70,
      color: Colors.grey.shade200,
      child: const Icon(Icons.person, size: 36, color: Colors.grey),
    );
  }

  Future<void> _openDocument(
      BuildContext context, ReportDocumentModel report) async {
    if (report.documentUrl == null || report.documentUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No document available')),
      );
      return;
    }
    final uri = Uri.parse(report.documentUrl!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      // After opening, mark as verified
      if (context.mounted && !report.verifiedByDoctor) {
        context.read<ReportsBloc>().add(VerifyReport(report.reportId));
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open document')),
        );
      }
    }
  }
}
