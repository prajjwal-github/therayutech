import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';
import 'package:therayu_user/components/loading_state/loading_summary.dart';
import 'package:therayu_user/components/state_views.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/user_profile/treatment_plan_model.dart';
import 'package:therayu_user/models/exercise/assigned_meditation_model.dart';
import 'package:therayu_user/services/exercise_library_service.dart';
import 'package:therayu_user/utils/colors.dart';

class UserProfileTreatmentPlanScreen extends StatefulWidget {
  final bool isLoading;
  final TreatmentPlanModel? treatmentPlanModel;
  const UserProfileTreatmentPlanScreen({
    super.key,
    this.isLoading = true,
    required this.treatmentPlanModel,
  });

  @override
  State<UserProfileTreatmentPlanScreen> createState() =>
      _UserProfileTreatmentPlanScreenState();
}

class _UserProfileTreatmentPlanScreenState
    extends State<UserProfileTreatmentPlanScreen> {
  List<AssignedMeditationModel> _meditations = [];

  @override
  void initState() {
    super.initState();
    _loadMeditations();
  }

  Future<void> _loadMeditations() async {
    try {
      final m = await ExerciseLibraryService().getAssignedMeditations();
      if (mounted) setState(() => _meditations = m);
    } catch (_) {
      // Non-fatal — the rest of the plan still renders.
    }
  }

  Widget _buildMeditationsAllotted() {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.meditationsAllotted,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 10),
        ..._meditations.map((m) {
          final meta = [
            if ((m.type ?? '').isNotEmpty) m.type!,
            if ((m.level ?? '').isNotEmpty) m.level!,
            if (m.duration != null && m.duration! > 0) t.minShort('${m.duration}'),
            if ((m.frequency ?? '').isNotEmpty) m.frequency!,
          ].join(' • ');
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x120A3547),
                    blurRadius: 8,
                    offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: const BoxDecoration(
                    color: Color(0x143FA5B1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.self_improvement,
                      color: Color(secondaryColor), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name,
                          style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Color(primaryColor))),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(meta,
                            style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 12,
                                color: Color(0xFF939393))),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (widget.isLoading) {
      return SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LoadingSummary(count: 4),
              const SizedBox(height: 16),
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              ListView.separated(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (_, _) {
                  return Container(
                    height: 56,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: const Color(inactiveColor).withAlpha(40),
                    ),
                  );
                },
                separatorBuilder: (_, _) {
                  return const SizedBox(height: 8);
                },
                itemCount: 2,
              ),
              const SizedBox(height: 16),
              LoadingSummary(count: 2),
            ],
          ),
        ),
      );
    }

    if (widget.treatmentPlanModel == null) {
      return AppEmpty(
        icon: Icons.assignment_outlined,
        title: t.tpNoTitle,
        subtitle: t.tpNoBody,
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTreatmentPlanRow(
              key: t.tpConsultingDoctor,
              value: widget.treatmentPlanModel!.consultingDoctor,
            ),
            _buildTreatmentPlanRow(
              key: t.tpPhysiotherapist,
              value: widget.treatmentPlanModel!.physiotherapist,
            ),
            _buildTreatmentPlanRow(
              key: t.summaryMode,
              value: widget.treatmentPlanModel!.mode,
            ),
            Row(
              children: [
                _buildTreatmentPlanRow(
                  key: t.labelDuration,
                  value: t.daysLabel('${widget.treatmentPlanModel!.duration.inDays}'),
                ),
                const SizedBox(width: 16),
                _buildTreatmentPlanRow(
                  key: t.tpFrequency,
                  value: t.sessionsPerWeek('${widget.treatmentPlanModel!.frequency}'),
                ),
              ],
            ),
            if (widget.treatmentPlanModel!.treatmentSessions.isNotEmpty) ...[
              const SizedBox(height: 16),
              buildTreatmentSession(
                  widget.treatmentPlanModel!.treatmentSessions),
            ],
            const SizedBox(height: 16),
            buildExerciseAllotted(
              exerciseAllotted: widget.treatmentPlanModel!.exerciseAllotted,
            ),
            if (_meditations.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildMeditationsAllotted(),
            ],
            if (widget.treatmentPlanModel!.prescribedMedicines.isNotEmpty) ...[
              const SizedBox(height: 16),
              buildPrescribedMedicines(
                medicines: widget.treatmentPlanModel!.prescribedMedicines,
              ),
            ],
            const SizedBox(height: 16),
            _buildTreatmentPlanRow(
              key: t.tpReviewDate,
              value: DateFormat(
                'dd MMM yyyy',
              ).format(widget.treatmentPlanModel!.reviewDate),
            ),
            _buildTreatmentPlanRow(
              key: t.tpTip,
              value: widget.treatmentPlanModel!.tip,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentPlanRow({required String key, required String? value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$key : ",
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(0xFF797373),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
            TextSpan(
              text: "$value",
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTreatmentSession(List<TreatmentSessionModel> treatmentSessions) {
    final t = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/treatment_session_icon.svg',
              height: 20,
              width: 16,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.treatmentSessions,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildCommonCard(
          child: ListView.separated(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final treatmentSession = treatmentSessions[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        treatmentSession.weekLabel.isNotEmpty
                            ? treatmentSession.weekLabel
                            : t.weekN('${index + 1}'),
                        style: TextStyle(
                          fontFamily: "PoppinsRegular",
                          color: Color(primaryColor),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.32,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            for (int i = 0; i < treatmentSessions.length; i++) {
                              treatmentSessions[i] = treatmentSessions[i]
                                  .copyWith(
                                    isExpanded: i == index
                                        ? !treatmentSessions[i].isExpanded
                                        : false,
                                  );
                            }
                          });
                        },
                        icon: SvgPicture.asset(
                          treatmentSession.isExpanded
                              ? "assets/icons/arrow_drop_down_icon.svg"
                              : "assets/icons/arrow_drop_right_icon.svg",
                        ),
                      ),
                    ],
                  ),
                  if (treatmentSession.isExpanded) ...[
                    if (treatmentSession.focusArea.isNotEmpty)
                      _buildTreatmentPlanRow(
                        key: t.tpFocusArea,
                        value: treatmentSession.focusArea,
                      ),
                    if (treatmentSession.keyExercise.isNotEmpty)
                      _buildTreatmentPlanRow(
                        key: t.tpKeyExercises,
                        value: treatmentSession.keyExercise,
                      ),
                    if (treatmentSession.duration > 0)
                      _buildTreatmentPlanRow(
                        key: t.labelDuration,
                        value: t.minsPerDay('${treatmentSession.duration}'),
                      ),
                    Text(
                      t.yourProgress,
                      style: const TextStyle(
                        fontFamily: "PoppinsRegular",
                        color: Color(0xFF797373),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.percentMovement(
                          (treatmentSession.progress * 100).toStringAsFixed(0)),
                      style: const TextStyle(
                        fontFamily: "PoppinsRegular",
                        color: Color(primaryColor),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      value: treatmentSession.progress,
                      color: Color(activeColor),
                      backgroundColor: Color(0xFFD9D9D9),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
            separatorBuilder: (context, index) {
              return const Divider(thickness: 1.5, color: Color(0xFFD9D9D9));
            },
            itemCount: treatmentSessions.length,
          ),
        ),
      ],
    );
  }

  Widget buildExerciseAllotted({
    required List<ExerciseModel> exerciseAllotted,
  }) {
    final t = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/running_icon.svg',
              height: 20,
              width: 16,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.exerciseAllotted,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.separated(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final exercise = exerciseAllotted[index];
            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 4),
                    blurRadius: 18,
                    spreadRadius: 0,
                    color: const Color(primaryColor).withAlpha(25),
                  ),
                ],
              ),
              child: ListTile(
                leading: Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset("assets/images/back_stretch.png"),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
                title: Text(
                  exercise.exercise,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Color(primaryColor),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.32,
                  ),
                ),
                subtitle: Row(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/clock_filled_icon.svg",
                      height: 11,
                      width: 11,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      t.minShort('${exercise.duration}'),
                      style: TextStyle(
                        fontFamily: "PoppinsRegular",
                        color: Color(primaryColor),
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                        letterSpacing: -0.32,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SvgPicture.asset(
                      "assets/icons/fired_flame_icon.svg",
                      height: 11,
                      width: 11,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      t.repsCount('${exercise.reps}'),
                      style: TextStyle(
                        fontFamily: "PoppinsRegular",
                        color: Color(primaryColor),
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                        letterSpacing: -0.32,
                      ),
                    ),
                  ],
                ),
                trailing: exercise.id == null
                    ? SvgPicture.asset("assets/icons/arrow_drop_right_icon.svg")
                    : IconButton(
                        tooltip:
                            exercise.completed ? t.markNotDone : t.markDone,
                        onPressed: () => context
                            .read<UserProfileBloc>()
                            .add(ToggleExerciseDone(exercise.id!)),
                        icon: Icon(
                          exercise.completed
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: exercise.completed
                              ? const Color(0xFF0AB41E)
                              : const Color(inactiveColor),
                        ),
                      ),
              ),
            );
          },
          separatorBuilder: (_, _) {
            return const SizedBox(height: 8);
          },
          itemCount: exerciseAllotted.length,
        ),
      ],
    );
  }

  /// Prescribed Medicines section (Figma) — driven by the plan's medicines
  /// the doctor added on the treatment plan.
  Widget buildPrescribedMedicines({
    required List<PrescribedMedicineModel> medicines,
  }) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.medication_outlined,
                size: 20, color: Color(secondaryColor)),
            const SizedBox(width: 12),
            Text(
              t.prescribedMedicines,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: medicines.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, index) {
            final m = medicines[index];
            // "500 mg · 2 times × 3 days" — omit any parts that are empty.
            final parts = <String>[
              if (m.dosage.isNotEmpty) m.dosage,
              if (m.frequency.isNotEmpty) m.frequency,
              if (m.durationDays > 0) t.daysCount('${m.durationDays}'),
            ];
            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 4),
                    blurRadius: 18,
                    spreadRadius: 0,
                    color: const Color(primaryColor).withAlpha(25),
                  ),
                ],
              ),
              child: ListTile(
                leading: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: const Color(secondaryColor).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.medication_liquid,
                      size: 22, color: Color(secondaryColor)),
                ),
                title: Text(
                  m.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Color(primaryColor),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.32,
                  ),
                ),
                subtitle: parts.isEmpty
                    ? null
                    : Text(
                        parts.join(' · '),
                        style: const TextStyle(
                          fontFamily: "PoppinsRegular",
                          color: Color(0xFF797373),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.32,
                        ),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCommonCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(primaryColor).withAlpha(25),
          ),
        ],
      ),
      child: child,
    );
  }
}
