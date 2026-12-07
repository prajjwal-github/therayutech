import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/services/report/report_pdf_service.dart';
import 'package:therayu_doctor/doctor_app/blocs/patient_profile/patient_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/patient_profile/patient_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/patient_profile/patient_profile_states.dart';
import 'package:therayu_doctor/doctor_app/components/assesment_summary.dart';
import 'package:therayu_doctor/doctor_app/components/medical_history.dart';
import 'package:therayu_doctor/doctor_app/components/patient_card.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile/treatment_plan.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile/progress_tracking.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/payment_summery_history.dart';
import 'package:therayu_doctor/utils/colors.dart';

class PatientProfileScreen extends StatelessWidget {
  final int userId;

  const PatientProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientProfileBloc()..add(LoadPatientProfile(userId)),
      child: BlocBuilder<PatientProfileBloc, PatientProfileState>(
        builder: (context, state) {
          if (state is PatientProfileInitial || state is PatientProfileLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is PatientProfileError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Patient Profile')),
              body: const Center(child: Text("Couldn't load patient profile. Please try again.")),
            );
          }
          if (state is PatientProfileLoaded) {
            return _PatientProfileContent(profile: state.profile);
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}

class _PatientProfileContent extends StatelessWidget {
  final PatientProfileModel profile;

  const _PatientProfileContent({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text(
          'Patient Profile',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.picture_as_pdf_outlined,
                color: Color(0xFF3FA5B1)),
            tooltip: 'Download PDF Report',
            onSelected: (value) {
              switch (value) {
                case 'summary':
                  ReportPdfService().sharePatientSummary(profile);
                case 'assessment':
                  ReportPdfService().sharePatientAssessment(profile);
                case 'prescription':
                  ReportPdfService().shareExercisePrescription(profile);
                case 'invoice':
                  ReportPdfService().shareInvoice(profile);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                  value: 'summary', child: Text('Patient Summary')),
              PopupMenuItem(
                  value: 'assessment', child: Text('Assessment Report')),
              PopupMenuItem(
                  value: 'prescription',
                  child: Text('Exercise Prescription')),
              PopupMenuItem(
                  value: 'invoice', child: Text('Payment Invoice')),
            ],
          ),
        ],
      ),
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            PatientDetailsCard(
              patientName: profile.patientFullName,
              patientNumber: '#${profile.patientId}',
              weight: profile.occupation ?? '—',
              age: profile.age ?? 0,
              gender: profile.gender ?? '—',
              patientId: profile.patientId.toString(),
              condition: profile.chiefComplaints ?? '—',
              lastVisit: profile.lastVisitLabel,
              profileImageUrl: profile.profilePicUrl,
            ),
            Container(
              color: const Color(0xfbffffff),
              height: 39.0,
              child: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.center,
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(width: 2, color: Color(0xfb3FA5B1)),
                  insets: EdgeInsets.symmetric(horizontal: 21.0),
                ),
                labelPadding: EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                tabs: [
                  _TabText("Health Overview"),
                  _TabText("Treatment Plan"),
                  _TabText("Progress Update"),
                  _TabText("Payment Status"),
                ],
              ),
            ),
            Expanded(
              child: Container(
                color: const Color(0xfbfdfdfd),
                child: TabBarView(
                  children: [
                    NestedScrollView(
                      headerSliverBuilder: (context, _) => [],
                      body: SingleChildScrollView(
                        padding: const EdgeInsets.all(18.0),
                        child: Column(
                          children: [
                            MedicalHistory(profile: profile),
                            const SizedBox(height: 22.0),
                            AssessmentSummary(profile: profile),
                          ],
                        ),
                      ),
                    ),
                    TreatmentPlan(
                      appointments: profile.appointments,
                      patientName: profile.patientFullName,
                      treatmentGoal: profile.treatmentGoal,
                      treatmentTimeline: profile.treatmentTimeline,
                      patientId: profile.patientId,
                    ),
                    ProgressUpdate(
                      userId: profile.patientId,
                      painLevel: profile.painLevel,
                      appointments: profile.appointments,
                      exerciseCount: profile.totalExerciseCount,
                    ),
                    SingleChildScrollView(
                      child: PaymentSummaryBox(
                        summary: profile.paymentSummary,
                        history: profile.paymentHistory,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabText extends StatelessWidget {
  final String label;
  const _TabText(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xfb0A3547),
        fontWeight: FontWeight.w700,
        fontSize: 14,
        fontFamily: 'Poppins',
      ),
    );
  }
}
