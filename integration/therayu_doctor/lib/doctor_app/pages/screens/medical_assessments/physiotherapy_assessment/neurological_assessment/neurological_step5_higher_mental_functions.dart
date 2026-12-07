import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/progress_tracking_section.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/progressive_assessment_service.dart';
import 'package:therayu_doctor/utils/images.dart';

class NeurologicalStep5HigherMentalFunctions extends StatefulWidget {
  const NeurologicalStep5HigherMentalFunctions({super.key});

  @override
  State<NeurologicalStep5HigherMentalFunctions> createState() =>
      _NeurologicalStep5HigherMentalFunctionsState();
}

class _NeurologicalStep5HigherMentalFunctionsState
    extends State<NeurologicalStep5HigherMentalFunctions> {
  final _formKey = GlobalKey<FormState>();
  // CR / Figma: progress-tracking block at the bottom of this final step.
  final _progressKey = GlobalKey<ProgressTrackingSectionState>();

  // Controllers
  late TextEditingController _gcsController;
  late TextEditingController _iqController;

  // State variables
  String? _memory;
  String? _speech;
  String? _rednessExam;
  String? _emotionalStatus;
  String? _delusion;
  String? _hallucination;
  List<String> _tremors = [];
  String? _upperLimbSynergy;
  String? _lowerLimbSynergy;
  List<String> _balanceTest = [];

  // Dropdown states
  bool _isTremorsExpanded = false;
  bool _isBalanceTestExpanded = false;

  bool _isInitialized = false;

  // Options
  final List<String> _memoryOptions = ['Recent', 'Recall', 'Remote'];
  final List<String> _speechOptions = ['Normal', 'Slurred'];
  final List<String> _presentAbsentOptions = ['Present', 'Absent'];
  final List<String> _synergyOptions = ['Flexor', 'Extensor'];

  final List<String> _tremorsOptions = [
    'Simple',
    'Compound',
    'Resting',
    'Intention',
    'Postural',
    'Fine',
    'Shivering',
  ];

  final List<String> _balanceTestOptions = [
    'Sitting Balance',
    'Kneel Standing',
    'Walking Balance',
    'Rhomberg\'s Test',
    'Tandem Standing',
    'Tandem Walking',
  ];

  @override
  void initState() {
    super.initState();
    _gcsController = TextEditingController();
    _iqController = TextEditingController();
  }

  void _initializeFromBloc(NeurologicalAssessmentData data) {
    if (!_isInitialized) {
      _gcsController.text = data.gcs ?? '';
      _iqController.text = data.iq ?? '';
      _memory = data.memory;
      _speech = data.speech;
      _rednessExam = data.rednessExam;
      _emotionalStatus = data.emotionalStatus;
      _delusion = data.delusion;
      _hallucination = data.hallucination;
      _tremors = List<String>.from(data.tremors ?? []);
      _upperLimbSynergy = data.upperLimbSynergy;
      _lowerLimbSynergy = data.lowerLimbSynergy;
      _balanceTest = List<String>.from(data.balanceTest ?? []);
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _gcsController.dispose();
    _iqController.dispose();
    super.dispose();
  }

  void _onBack() {
    context.read<NeurologicalAssessmentBloc>().add(GoToStep(3));
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final examData = NeurologicalAssessmentData(
        assessmentType: 'Neurological Assessment',
        gcs: _gcsController.text.isEmpty ? null : _gcsController.text,
        iq: _iqController.text.isEmpty ? null : _iqController.text,
        memory: _memory,
        speech: _speech,
        rednessExam: _rednessExam,
        emotionalStatus: _emotionalStatus,
        delusion: _delusion,
        hallucination: _hallucination,
        tremors: _tremors,
        upperLimbSynergy: _upperLimbSynergy,
        lowerLimbSynergy: _lowerLimbSynergy,
        balanceTest: _balanceTest,
      );

      final bloc = context.read<NeurologicalAssessmentBloc>();
      bloc.add(UpdateNeurologicalExam(examData));
      _submitAssessment(bloc.appointmentId, examData);
    }
  }

  Future<void> _submitAssessment(int appointmentId, NeurologicalAssessmentData data) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await AssessmentService().submitNeurologicalAssessment(appointmentId, data);
      // CR / Figma: persist the progress-tracking block (bottom of the form)
      // via the progressive-assessment endpoint so it feeds the Progress tab.
      final progress = _progressKey.currentState?.collect();
      if (progress != null) {
        try {
          await ProgressiveAssessmentService().save(appointmentId, progress);
        } catch (_) {/* non-fatal: the assessment itself is already saved */}
      }
      if (mounted) {
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Assessment Saved'),
            content: const Text('Neurological assessment submitted successfully.'),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Finish'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Submission Failed'),
            content: const Text("Couldn't save data. Please try again."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NeurologicalAssessmentBloc, NeurologicalAssessmentState>(
      builder: (context, state) {
        if (state is NeurologicalAssessmentLoaded) {
          _initializeFromBloc(state.data);

          return Form(
              key: _formKey,
              child: Column(
                children: [
                  const Divider(height: 1, color: Color(0xFFD8D8D8)),
                  StepIndicator(
                    currentStep: 5,
                    totalSteps: 5,
                    onStepTapped: (stepIndex) {
                      context.read<NeurologicalAssessmentBloc>().add(
                        GoToStep(stepIndex),
                      );
                    },
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          StepHeader(
                            assetPath: Assessment.higherMentalFunctionsIcon,
                            title: 'Higher Mental Functions',
                          ),
                          const SizedBox(height: 29),

                          Row(
                            children: [
                              Expanded(
                                child: LabeledTextField(
                                  label: "GCS",
                                  controller: _gcsController,
                                  hint: "Enter GCS score",
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: LabeledTextField(
                                  label: "IQ",
                                  controller: _iqController,
                                  hint: "Enter IQ",
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 25),

                          // Memory
                          RadioButtonGroup(
                            label: 'Memory',
                            selectedValue: _memory,
                            options: _memoryOptions,
                            onChanged: (value) =>
                                setState(() => _memory = value),
                          ),
                          const SizedBox(height: 27),

                          // Speech
                          HorizontalRadioButtonGroup(
                            label: 'Speech',
                            selectedValue: _speech,
                            options: _speechOptions,
                            onChanged: (value) =>
                                setState(() => _speech = value),
                          ),
                          const SizedBox(height: 26),

                          // Redness
                          HorizontalRadioButtonGroup(
                            label: 'Redness',
                            selectedValue: _rednessExam,
                            options: _presentAbsentOptions,
                            onChanged: (value) =>
                                setState(() => _rednessExam = value),
                          ),
                          const SizedBox(height: 26),

                          // Emotional Status
                          HorizontalRadioButtonGroup(
                            label: 'Emotional Status',
                            selectedValue: _emotionalStatus,
                            options: _presentAbsentOptions,
                            onChanged: (value) =>
                                setState(() => _emotionalStatus = value),
                          ),
                          const SizedBox(height: 26),

                          // Delusion
                          HorizontalRadioButtonGroup(
                            label: 'Delusion',
                            selectedValue: _delusion,
                            options: _presentAbsentOptions,
                            onChanged: (value) =>
                                setState(() => _delusion = value),
                          ),
                          const SizedBox(height: 26),

                          // Hallucination
                          HorizontalRadioButtonGroup(
                            label: 'Hallucination',
                            selectedValue: _hallucination,
                            options: _presentAbsentOptions,
                            onChanged: (value) =>
                                setState(() => _hallucination = value),
                          ),
                          const SizedBox(height: 30),

                          // Tremors Multi-select
                          MultiSelectDropdown(
                            label: 'Tremors',
                            selectedValues: _tremors,
                            options: _tremorsOptions,
                            hint: 'Select all that apply',
                            isExpanded: _isTremorsExpanded,
                            onTap: () => setState(
                              () => _isTremorsExpanded = !_isTremorsExpanded,
                            ),
                            onSelectionChanged: (newSelection) => setState(() {
                              _tremors = newSelection;
                            }),
                          ),
                          const SizedBox(height: 23),

                          // Synergy Pattern / Limb Attitude Section
                          StepHeader(title: 'Synergy Pattern / Limb Attitude'),
                          const SizedBox(height: 22),

                          // Upper Limb
                          HorizontalRadioButtonGroup(
                            label: 'Upper Limb',
                            selectedValue: _upperLimbSynergy,
                            options: _synergyOptions,
                            onChanged: (value) =>
                                setState(() => _upperLimbSynergy = value),
                          ),
                          const SizedBox(height: 21),

                          // Lower Limb
                          HorizontalRadioButtonGroup(
                            label: 'Lower Limb',
                            selectedValue: _lowerLimbSynergy,
                            options: _synergyOptions,
                            onChanged: (value) =>
                                setState(() => _lowerLimbSynergy = value),
                          ),
                          const SizedBox(height: 24),

                          // Balance Test Multi-select
                          MultiSelectDropdown(
                            label: 'Balance Test',
                            selectedValues: _balanceTest,
                            options: _balanceTestOptions,
                            hint: 'Select all that apply',
                            isExpanded: _isBalanceTestExpanded,
                            onTap: () => setState(
                              () => _isBalanceTestExpanded =
                                  !_isBalanceTestExpanded,
                            ),
                            onSelectionChanged: (newSelection) => setState(() {
                              _balanceTest = newSelection;
                            }),
                          ),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 12),
                          // CR / Figma: progress-tracking block.
                          ProgressTrackingSection(key: _progressKey),
                        ],
                      ),
                    ),
                  ),

                  // Navigation
                  AssessmentNavigation(
                    onBackPressed: _onBack,
                    onNextPressed: _onNext,
                  ),
                ],
              ),
            );
        } else if (state is NeurologicalAssessmentError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                    "Couldn't load data. Please try again.",
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
