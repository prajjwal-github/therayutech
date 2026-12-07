import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/doctor/doctor_bloc.dart';
import 'package:therayu_user/components/state_views.dart';
import 'package:therayu_user/blocs/doctor/doctor_event.dart';
import 'package:therayu_user/blocs/doctor/doctor_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/responses/doctor_profile_response_model.dart';
import 'package:therayu_user/screens/doctor_details_screen_components/doctor_availability_screen.dart';
import 'package:therayu_user/screens/doctor_details_screen_components/doctor_details_screen.dart';
import 'package:therayu_user/screens/doctor_details_screen_components/doctor_review_screen.dart';
import 'package:therayu_user/utils/colors.dart';

class DoctorDetailsMainScreen extends StatefulWidget {
  final int doctorId;
  const DoctorDetailsMainScreen({super.key, required this.doctorId});

  @override
  State<DoctorDetailsMainScreen> createState() =>
      _DoctorDetailsMainScreenState();
}

class _DoctorDetailsMainScreenState extends State<DoctorDetailsMainScreen> {
  // Cached so availability/review state changes never wipe it
  DoctorProfileResponseModel? _cachedDoctor;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocProvider(
      create: (_) =>
          DoctorBloc()..add(LoadDoctorDetails(doctorId: widget.doctorId)),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(
            t.doctorDetailsTitle,
            style: const TextStyle(
              fontFamily: "Poppins",
              color: Color(primaryColor),
              fontWeight: FontWeight.w700,
              fontSize: 16,
              letterSpacing: -0.32,
            ),
          ),
        ),
        body: BlocConsumer<DoctorBloc, DoctorState>(
          // Cache the doctor only when DoctorLoaded arrives.
          // Availability states must NOT clear _cachedDoctor.
          listener: (context, state) {
            if (state is DoctorLoaded) {
              setState(() => _cachedDoctor = state.doctorDetails);
            }
          },
          builder: (context, state) {
            final isLoading = state is DoctorLoading || state is DoctorInitial;

            if (state is DoctorError) {
              return AppError(
                message: t.doctorDetailsLoadFailed,
                onRetry: () => context
                    .read<DoctorBloc>()
                    .add(LoadDoctorDetails(doctorId: widget.doctorId)),
              );
            }

            return DefaultTabController(
              length: 3,
              // Open straight on the Availability tab so "Book Appointment"
              // shows slots immediately (booked slots appear disabled).
              initialIndex: 1,
              child: Column(
                children: [
                  _buildDoctorProfileHeader(
                    t: t,
                    screenWidth: screenWidth,
                    doctor: _cachedDoctor,
                    isLoading: isLoading,
                  ),
                  _buildTabBar(t),
                  Expanded(
                    child: TabBarView(
                      children: [
                        DoctorDetailsScreen(
                          doctor: _cachedDoctor,
                          isLoading: isLoading,
                        ),
                        DoctorAvailabilityScreen(
                          doctorId: widget.doctorId,
                          doctorName: _cachedDoctor?.basicDetails.fullName ?? '',
                          isLoading: isLoading,
                          doctorFee: _cachedDoctor?.basicDetails.fees,
                          onlineFee: _cachedDoctor?.basicDetails.onlineFees,
                          offlineFee: _cachedDoctor?.basicDetails.offlineFees,
                        ),
                        DoctorReviewScreen(
                          reviews: _cachedDoctor?.reviews,
                          isLoading: isLoading,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDoctorProfileHeader({
    required AppLocalizations t,
    required double screenWidth,
    required DoctorProfileResponseModel? doctor,
    bool isLoading = true,
  }) {
    return SizedBox(
      width: double.maxFinite,
      height: 200,
      child: Stack(
        children: [
          // background
          Container(
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [const Color(0xFF0A3547), const Color(0xFF195459)],
              ),
            ),
          ),
          // profile pic
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              height: 100,
              width: 100,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFFFFFF),
              ),
              child: isLoading || doctor == null
                  ? CircleAvatar(
                      backgroundColor: const Color(inactiveColor).withAlpha(40),
                      child: (Icon(Icons.person, size: 40)),
                    )
                  : CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage:
                          (doctor.basicDetails.profilePic.isNotEmpty &&
                              doctor.basicDetails.profilePic.startsWith('http'))
                          ? NetworkImage(doctor.basicDetails.profilePic)
                          : null,
                      child: doctor.basicDetails.profilePic.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.grey,
                            )
                          : null,
                    ),
            ),
          ),

          Positioned(
            top: 80,
            child: Container(
              width: screenWidth * 0.75,
              padding: EdgeInsets.only(left: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isLoading) ...[
                    // name loading
                    Container(
                      height: 24,
                      width: 150,
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: const Color(inactiveColor).withAlpha(40),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    // specilization loading
                    Container(
                      height: 16,
                      width: 200,
                      decoration: BoxDecoration(
                        color: const Color(inactiveColor).withAlpha(40),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ] else if (doctor != null) ...[
                    Text(
                      t.doctorNamed(doctor.basicDetails.fullName),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: "Poppins",
                        color: Color(primaryColor),
                        fontWeight: FontWeight.w600,
                        fontSize: 20,
                        letterSpacing: -0.32,
                      ),
                    ),
                    Text(
                      doctor.basicDetails.specialisation,
                      style: const TextStyle(
                        fontFamily: "Poppins",
                        color: Color(primaryColor),
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        letterSpacing: -0.32,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Builder(builder: (_) {
                      final b = doctor.basicDetails;
                      final on = b.onlineFees, off = b.offlineFees;
                      String feeText;
                      if (on != null && on > 0 && off != null && off > 0 && on != off) {
                        feeText = t.feeOnlineClinic(
                            on.toStringAsFixed(0), off.toStringAsFixed(0));
                      } else {
                        final f = (on != null && on > 0)
                            ? on
                            : (off != null && off > 0)
                                ? off
                                : b.fees;
                        feeText = f > 0
                            ? t.consultationAmount(f.toStringAsFixed(0))
                            : t.consultationFeeNotSet;
                      }
                      return Row(
                        children: [
                          const Icon(Icons.payments_outlined,
                              size: 14, color: Color(secondaryColor)),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              feeText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: "Poppins",
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(secondaryColor),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ] else
                    Text(t.errorLoadingData),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(AppLocalizations t) {
    return TabBar(
      indicatorWeight: 2,
      tabs: [
        Tab(text: t.tabDetails),
        Tab(text: t.tabAvailability),
        Tab(text: t.tabReview),
      ],
    );
  }
}
