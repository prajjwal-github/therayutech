import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/progress_tracking_section.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/progressive_assessment_service.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class Step7DiagnosisFormulation extends StatefulWidget {
  const Step7DiagnosisFormulation({super.key});

  @override
  State<Step7DiagnosisFormulation> createState() =>
      _Step7DiagnosisFormulationState();
}

class _Step7DiagnosisFormulationState extends State<Step7DiagnosisFormulation> {
  // CR / Figma: progress-tracking block at the bottom of this final step.
  final _progressKey = GlobalKey<ProgressTrackingSectionState>();
  // Dosha Imbalance
  List<String> doshaImbalanceSelected = [];
  final TextEditingController doshaDetailsController = TextEditingController();

  // Dhatu Imbalance
  List<String> dhatuImbalanceSelected = [];
  final TextEditingController dhatuDetailsController = TextEditingController();

  // Treatment Plan
  final TextEditingController dietController = TextEditingController();
  final TextEditingController lifestyleController = TextEditingController();
  List<String> exercisesList = [];
  final TextEditingController exerciseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    final state = context.read<AyurvedicAssessmentBloc>().state;
    if (state is AssessmentLoaded) {
      setState(() {
        doshaImbalanceSelected = state.data.doshaImbalanceSelected ?? [];
        doshaDetailsController.text = state.data.doshaImbalanceDetails ?? '';
        dhatuImbalanceSelected = state.data.dhatuImbalanceSelected ?? [];
        dhatuDetailsController.text = state.data.dhatuImbalanceDetails ?? '';
        dietController.text = state.data.treatmentDiet ?? '';
        lifestyleController.text = state.data.treatmentLifestyle ?? '';
        exercisesList = state.data.treatmentExercises ?? [];
      });
    }
  }

  void _updateData() {
    final currentState = context.read<AyurvedicAssessmentBloc>().state;
    if (currentState is AssessmentLoaded) {
      context.read<AyurvedicAssessmentBloc>().add(
        UpdateDiagnosisFormulation(
          currentState.data.copyWith(
            doshaImbalanceSelected: doshaImbalanceSelected,
            doshaImbalanceDetails: doshaDetailsController.text,
            dhatuImbalanceSelected: dhatuImbalanceSelected,
            dhatuImbalanceDetails: dhatuDetailsController.text,
            treatmentDiet: dietController.text,
            treatmentLifestyle: lifestyleController.text,
            treatmentExercises: exercisesList,
          ),
        ),
      );
    }
  }

  void _onBack() {
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(5));
  }

  void _onNext() {
    _updateData();
    final bloc = context.read<AyurvedicAssessmentBloc>();
    final state = bloc.state;
    if (state is! AssessmentLoaded) return;
    _submitAssessment(bloc.appointmentId, state.data);
  }

  Future<void> _submitAssessment(int appointmentId, dynamic data) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await AssessmentService().submitAyurvedicAssessment(appointmentId, data);
      // CR / Figma: persist the progress-tracking block via the progressive-
      // assessment endpoint so it feeds the Progress tab.
      final progress = _progressKey.currentState?.collect();
      if (progress != null) {
        try {
          await ProgressiveAssessmentService().save(appointmentId, progress);
        } catch (_) {/* non-fatal */}
      }
      if (mounted) {
        Navigator.of(context).pop(); // dismiss loader
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // dismiss loader
        _showErrorDialog("Couldn't save assessment. Please try again.");
      }
    }
  }

  void _toggleDoshaImbalance(String dosha) {
    setState(() {
      if (doshaImbalanceSelected.contains(dosha)) {
        doshaImbalanceSelected.remove(dosha);
      } else {
        doshaImbalanceSelected.add(dosha);
      }
    });
  }

  void _toggleDhatuImbalance(String dhatu) {
    setState(() {
      if (dhatuImbalanceSelected.contains(dhatu)) {
        dhatuImbalanceSelected.remove(dhatu);
      } else {
        dhatuImbalanceSelected.add(dhatu);
      }
    });
  }

  void _addExercise() {
    if (exerciseController.text.trim().isNotEmpty) {
      setState(() {
        exercisesList.add(exerciseController.text.trim());
        exerciseController.clear();
      });
    }
  }

  void _removeExercise(int index) {
    setState(() {
      exercisesList.removeAt(index);
    });
  }

  @override
  void dispose() {
    doshaDetailsController.dispose();
    dhatuDetailsController.dispose();
    dietController.dispose();
    lifestyleController.dispose();
    exerciseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Color(0xFFACACAC)),
        title: const Text(
          "Ayurvedic Assessment",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(primaryColor),
            letterSpacing: -0.32,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          const Divider(height: 1, color: Color(0xFFD8D8D8)),
          // progress indicator
          StepIndicator(
            currentStep: 7,
            totalSteps: 7,
            onStepTapped: (stepIndex) {
              context.read<AyurvedicAssessmentBloc>().add(GoToStep(stepIndex));
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // header
                  StepHeader(
                    assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                    title: 'Diagnosis Formulation',
                  ),

                  const SizedBox(height: 30),

                  // Dosha Imbalance
                  _buildSectionTitle('Dosha Imbalance'),
                  const SizedBox(height: 12),

                  // Dosha selection chips
                  Row(
                    children: [
                      Expanded(child: _buildDoshaChip('Vata')),
                      const SizedBox(width: 20),
                      Expanded(child: _buildDoshaChip('Pitta')),
                      const SizedBox(width: 20),
                      Expanded(child: _buildDoshaChip('Kapha')),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Selected doshas
                  if (doshaImbalanceSelected.isNotEmpty)
                    Container(
                      width: double.maxFinite,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Color(0x1aA9A9A9),
                        borderRadius: BorderRadius.circular(8),
                        border: BoxBorder.all(color: Color(0xffEBEBEB)),
                      ),
                      child: Wrap(
                        spacing: 23,
                        runSpacing: 23,
                        children: doshaImbalanceSelected.map((dosha) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0x4dA9A9A9),
                              borderRadius: BorderRadius.circular(8),
                              border: BoxBorder.all(
                                color: Color(0xffEBEBEB),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  dosha,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: Color(primaryColor),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                GestureDetector(
                                  onTap: () => _toggleDoshaImbalance(dosha),
                                  child: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: Color(0xff5A5A5A),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                  // Dosha details
                  _buildTextArea(
                    controller: doshaDetailsController,
                    hintText: 'Enter the details...',
                  ),

                  const SizedBox(height: 24),

                  // Dhatu Imbalance
                  _buildSectionTitle('Dhatu Imbalance'),
                  const SizedBox(height: 16),

                  _buildCheckboxGroup(
                    selectedOptions: dhatuImbalanceSelected,
                    options: [
                      'Rasa',
                      'Rakta',
                      'Mamsa',
                      'Meda',
                      'Asthi',
                      'Majja',
                      'Shukra',
                    ],
                    onChanged: _toggleDhatuImbalance,
                  ),

                  const SizedBox(height: 16),

                  // Dhatu details
                  _buildTextArea(
                    controller: dhatuDetailsController,
                    hintText: 'Enter the details...',
                  ),

                  const SizedBox(height: 24),

                  // Treatment Plan
                  StepHeader(
                    assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                    title: 'Treatment Plan',
                  ),

                  const SizedBox(height: 24),

                  // Diet
                  _buildSectionTitle('Diet'),
                  const SizedBox(height: 12),
                  _buildTextArea(
                    controller: dietController,
                    hintText: 'Enter the details...',
                  ),

                  const SizedBox(height: 24),

                  // Lifestyle
                  _buildSectionTitle('Lifestyle'),
                  const SizedBox(height: 12),
                  _buildTextArea(
                    controller: lifestyleController,
                    hintText: 'Enter the details...',
                  ),

                  const SizedBox(height: 24),

                  // Exercises
                  _buildSectionTitle('Exercises'),
                  const SizedBox(height: 12),

                  // Add exercise button
                  GestureDetector(
                    onTap: () => _showAddExerciseDialog(),
                    child: Container(
                      width: double.maxFinite,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color(0x4d8D7575)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: Color(0xff646464), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Add Exercises',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              letterSpacing: -0.32,
                              color: Color(0xff646464),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Exercise list
                  if (exercisesList.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      child: Column(
                        children: exercisesList.asMap().entries.map((entry) {
                          int index = entry.key;
                          String exercise = entry.value;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    exercise,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _removeExercise(index),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 12),
                  // CR / Figma: progress-tracking block.
                  ProgressTrackingSection(key: _progressKey),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // navigation buttons
          AssessmentNavigation(onBackPressed: _onBack, onNextPressed: _onNext),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Color(primaryColor),
      ),
    );
  }

  Widget _buildDoshaChip(String dosha) {
    final isSelected = doshaImbalanceSelected.contains(dosha);
    return GestureDetector(
      onTap: () => _toggleDoshaImbalance(dosha),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0x263FA5B1) : Color(0x1AA9A9A9),
          borderRadius: BorderRadius.circular(8),
          border: BoxBorder.all(color: Color(0xffEBEBEB), width: 1),
        ),
        child: Text(
          dosha,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: Color(primaryColor),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxGroup({
    required List<String> selectedOptions,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        ...options.map((option) {
          final isSelected = selectedOptions.contains(option);

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: InkWell(
              onTap: () => onChanged(option),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [
                                Color(secondaryColor),
                                Color(0xff55C3D0),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected ? null : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? const Color.fromARGB(0, 208, 208, 208)
                            : const Color(0xff5A5A5A),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      option,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTextArea({
    required TextEditingController controller,
    required String hintText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0x1aA9A9A9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xffebebeb), width: 1),
      ),
      child: TextField(
        controller: controller,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            fontSize: 14,
            letterSpacing: -0.32,
            color: Color(0xff939393),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  void _showAddExerciseDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Exercise'),
          content: TextField(
            controller: exerciseController,
            decoration: const InputDecoration(
              hintText: 'Enter exercise name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _addExercise();
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Assessment Saved'),
          content: const Text('Ayurvedic assessment submitted successfully.'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Finish'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Submission Failed'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
