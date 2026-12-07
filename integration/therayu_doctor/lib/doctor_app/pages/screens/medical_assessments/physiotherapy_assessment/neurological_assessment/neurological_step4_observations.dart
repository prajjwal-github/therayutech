import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:therayu_doctor/utils/degree_input.dart';

class NeurologicalStep4Observations extends StatefulWidget {
  const NeurologicalStep4Observations({super.key});

  @override
  State<NeurologicalStep4Observations> createState() =>
      _NeurologicalStep4PhysicalExaminationState();
}

class _NeurologicalStep4PhysicalExaminationState
    extends State<NeurologicalStep4Observations> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _facialExpressionController;
  late TextEditingController _customJointStiffnessController;
  late TextEditingController _anteriorViewController;
  late TextEditingController _lateralViewController;
  late TextEditingController _posteriorViewController;

  // State variables
  String? _swelling;
  String? _built;
  String? _nutrition;
  String? _skinColour;
  String? _clubbings;
  String? _conditionOfSkin;
  List<String> _decubitus = [];
  String? _redness;
  String? _cyanosis;
  String? _jointStiffness;
  List<String> _affectedSites = [];
  Map<String, Map<String, String>> _romData = {};
  List<String> _gaitAssessmentList = [];

  // Dropdown states
  bool _isSkinColourExpanded = false;
  bool _isDecubitusExpanded = false;
  bool _isGaitAssessmentExpanded = false;

  bool _isInitialized = false;

  // Options
  final List<String> _skinColourOptions = [
    'Normal',
    'Pale',
    'Flushed',
    'Jaundiced',
    'Cyanotic',
    'Mottled',
  ];

  final List<String> _decubitusOptions = ['Supine', 'Side Lying', 'Sitting'];

  final List<String> _gaitAssessmentOptions = [
    'Normal',
    'Antalgic',
    'Trendelenburg',
    'Ataxic',
    'Hemiplegic',
    'Spastic (Scissor)',
    'Parkinsonian',
  ];

  @override
  void initState() {
    super.initState();
    _facialExpressionController = TextEditingController();
    _customJointStiffnessController = TextEditingController();
    _anteriorViewController = TextEditingController();
    _lateralViewController = TextEditingController();
    _posteriorViewController = TextEditingController();
  }

  void _initializeFromBloc(NeurologicalAssessmentData data) {
    if (!_isInitialized) {
      _swelling = data.swelling;
      _built = data.built;
      _nutrition = data.nutrition;
      _facialExpressionController.text = data.facialExpression ?? '';
      _skinColour = data.skinColour;
      _clubbings = data.clubbings;
      _conditionOfSkin = data.conditionOfSkin;
      _decubitus = List<String>.from(data.decubitus ?? []);
      _redness = data.redness;
      _cyanosis = data.cyanosis;
      _jointStiffness = data.jointStiffness;
      _customJointStiffnessController.text = data.customJointStiffness ?? '';

      _affectedSites = List<String>.from(data.affectedSites ?? []);
      _romData = Map<String, Map<String, String>>.from(data.romData ?? {});

      _anteriorViewController.text = data.anteriorView ?? '';
      _lateralViewController.text = data.lateralView ?? '';
      _posteriorViewController.text = data.posteriorView ?? '';
      _gaitAssessmentList = List<String>.from(data.gaitAssessmentList ?? []);
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _facialExpressionController.dispose();
    _customJointStiffnessController.dispose();
    _anteriorViewController.dispose();
    _lateralViewController.dispose();
    _posteriorViewController.dispose();
    super.dispose();
  }

  void _onBack() {
    context.read<NeurologicalAssessmentBloc>().add(GoToStep(2));
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final observationsData = NeurologicalAssessmentData(
        assessmentType: 'Neurological Assessment',
        swelling: _swelling,
        built: _built,
        nutrition: _nutrition,
        facialExpression: _facialExpressionController.text.isEmpty
            ? null
            : _facialExpressionController.text,
        skinColour: _skinColour,
        clubbings: _clubbings,
        conditionOfSkin: _conditionOfSkin,
        decubitus: _decubitus,
        redness: _redness,
        cyanosis: _cyanosis,
        jointStiffness: _jointStiffness,
        customJointStiffness: _customJointStiffnessController.text.isEmpty
            ? null
            : _customJointStiffnessController.text,
        affectedSites: _affectedSites,
        romData: _romData,
        anteriorView: _anteriorViewController.text.isEmpty
            ? null
            : _anteriorViewController.text,
        lateralView: _lateralViewController.text.isEmpty
            ? null
            : _lateralViewController.text,
        posteriorView: _posteriorViewController.text.isEmpty
            ? null
            : _posteriorViewController.text,
        gaitAssessmentList: _gaitAssessmentList,
      );

      context.read<NeurologicalAssessmentBloc>().add(
        UpdateObservations(observationsData),
      );
      context.read<NeurologicalAssessmentBloc>().add(GoToStep(4));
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
                    currentStep: 4,
                    totalSteps: 5,
                    onStepTapped: (stepIndex) {
                      context.read<NeurologicalAssessmentBloc>().add(
                        GoToStep(stepIndex),
                      );
                    },
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 23),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          StepHeader(
                            assetPath: Assessment.observationsIcon,
                            title: 'Observations',
                          ),
                          const SizedBox(height: 16),

                          // Swelling
                          RadioButtonGroup(
                            label: "Swelling",
                            selectedValue: _swelling,
                            options: const ['Grade 1', 'Grade 2', 'Grade 3'],
                            onChanged: (value) =>
                                setState(() => _swelling = value),
                            // columns: 3,
                          ),
                          const SizedBox(height: 24),

                          // Built
                          RadioButtonGroup(
                            label: "Built",
                            selectedValue: _built,
                            options: const [
                              'Ectomorphic',
                              'Mesomorphic',
                              'Endomorphic',
                            ],
                            onChanged: (value) =>
                                setState(() => _built = value),
                            // columns: 3,
                          ),
                          const SizedBox(height: 24),

                          // Nutrition
                          HorizontalRadioButtonGroup(
                            label: "Nutrition",
                            selectedValue: _nutrition,
                            options: const ['Wellneries', 'Underneries'],
                            onChanged: (value) =>
                                setState(() => _nutrition = value),
                            columns: 2,
                          ),
                          const SizedBox(height: 24),

                          // Facial Expression
                          LabeledTextField(
                            label: "Facial Expression",
                            controller: _facialExpressionController,
                            hint: "Enter facial expression...",
                            maxLines: 2,
                          ),
                          const SizedBox(height: 27),

                          // Skin Colour
                          CustomDropdown(
                            label: "Skin Colour",
                            value: _skinColour,
                            options: _skinColourOptions,
                            hint: "Select skin colour",
                            isExpanded: _isSkinColourExpanded,
                            onTap: () => setState(
                              () => _isSkinColourExpanded =
                                  !_isSkinColourExpanded,
                            ),
                            onSelected: (value) => setState(() {
                              _skinColour = _skinColour == value ? null : value;
                              _isSkinColourExpanded = false;
                            }),
                          ),
                          const SizedBox(height: 22),

                          // Clubbings
                          HorizontalRadioButtonGroup(
                            label: "Clubbings",
                            selectedValue: _clubbings,
                            options: const ['Present', 'Absent'],
                            onChanged: (value) =>
                                setState(() => _clubbings = value),
                            columns: 2,
                          ),
                          const SizedBox(height: 25),

                          // Condition of Skin
                          RadioButtonGroup(
                            label: "Condition of Skin",
                            selectedValue: _conditionOfSkin,
                            options: const ['Dry', 'Hydrated', 'Scaly'],
                            onChanged: (value) =>
                                setState(() => _conditionOfSkin = value),
                          ),
                          const SizedBox(height: 25),

                          // Decubitus
                          MultiSelectDropdown(
                            label: "Decubitus",
                            selectedValues: _decubitus,
                            options: _decubitusOptions,
                            hint: "Select positions",
                            isExpanded: _isDecubitusExpanded,
                            onTap: () => setState(
                              () =>
                                  _isDecubitusExpanded = !_isDecubitusExpanded,
                            ),
                            onSelectionChanged: (newSelection) => setState(() {
                              _decubitus = newSelection;
                            }),
                          ),
                          const SizedBox(height: 26),

                          // Redness, Cyanosis, joint stiffness
                          HorizontalRadioButtonGroup(
                            label: "Redness",
                            selectedValue: _redness,
                            options: const ['Present', 'Absent'],
                            onChanged: (value) =>
                                setState(() => _redness = value),
                            columns: 2,
                          ),
                          const SizedBox(height: 25),

                          HorizontalRadioButtonGroup(
                            label: "Cyanosis",
                            selectedValue: _cyanosis,
                            options: const ['Present', 'Absent'],
                            onChanged: (value) =>
                                setState(() => _cyanosis = value),
                            columns: 2,
                          ),
                          const SizedBox(height: 25),

                          // Joint Stiffness
                          HorizontalRadioButtonGroup(
                            label: "Joint Stiffness",
                            selectedValue: _jointStiffness,
                            options: const ['Present', 'Absent'],
                            onChanged: (value) =>
                                setState(() => _jointStiffness = value),
                            showOtherOption: false,
                            columns: 2,
                          ),
                          if (_jointStiffness == 'Present') ...[
                            const SizedBox(height: 12),
                            LabeledTextField(
                              label: "Specify Joint Stiffness",
                              controller: _customJointStiffnessController,
                              hint: "Describe the joint stiffness...",
                            ),
                          ],
                          const SizedBox(height: 31),

                          // Range of Motion Section
                          StepHeader(title: 'Range of Motion (ROM)'),
                          const SizedBox(height: 25),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Affected Site(s)',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                  color: Color(primaryColor),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // pain selectr
                              PainSiteSelector(
                                key: const ValueKey('pain_site_selector'),
                                initialSelectedSites: _affectedSites,
                                onSelectionChanged: (newSites) {
                                  setState(() {
                                    _affectedSites = newSites;
                                    _romData.removeWhere(
                                      (key, value) => !newSites.contains(key),
                                    );
                                  });
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          // ROM Input for each selected site
                          if (_affectedSites.isNotEmpty) ...[
                            ..._affectedSites.map((site) {
                              return ROMInputWidget(
                                key: ValueKey(site),
                                site: site,
                                romData: _romData[site],
                                onROMChanged: (romData) {
                                  setState(() {
                                    _romData[site] = romData;
                                  });
                                },
                              );
                            }),
                          ],

                          const SizedBox(height: 34),

                          // Posture Assessment Section
                          StepHeader(title: 'Posture Assessment'),

                          const SizedBox(height: 7),

                          // Anterior View
                          LabeledTextField(
                            label: "Anterior View",
                            controller: _anteriorViewController,
                            hint: "Describe anterior view observations...",
                            maxLines: 2,
                            textAlignVertical: TextAlignVertical.top,
                          ),
                          const SizedBox(height: 21),

                          // Lateral View
                          LabeledTextField(
                            label: "Lateral View",
                            controller: _lateralViewController,
                            hint: "Describe lateral view observations...",
                            maxLines: 2,
                            textAlignVertical: TextAlignVertical.top,
                          ),
                          const SizedBox(height: 20),

                          // Posterior View
                          LabeledTextField(
                            label: "Posterior View",
                            controller: _posteriorViewController,
                            hint: "Describe posterior view observations...",
                            maxLines: 2,
                            textAlignVertical: TextAlignVertical.top,
                          ),
                          const SizedBox(height: 25),

                          MultiSelectDropdown(
                            label: "Gait Assessment",
                            selectedValues: _gaitAssessmentList,
                            options: _gaitAssessmentOptions,
                            hint: "Select all that apply",
                            isExpanded: _isGaitAssessmentExpanded,
                            onTap: () => setState(
                              () => _isGaitAssessmentExpanded =
                                  !_isGaitAssessmentExpanded,
                            ),
                            onSelectionChanged: (newSelection) => setState(() {
                              _gaitAssessmentList = newSelection;
                            }),
                          ),
                          const SizedBox(height: 40),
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

// Body Map Selector Component
class BodyMapSelector extends StatelessWidget {
  final List<String> selectedSites;
  final ValueChanged<List<String>> onSelectionChanged;
  final String label;

  const BodyMapSelector({
    super.key,
    required this.selectedSites,
    required this.onSelectionChanged,
    required this.label,
  });

  // Joint/Site options for body map
  static const List<String> _jointOptions = [
    'Shoulder (R)',
    'Shoulder (L)',
    'Elbow (R)',
    'Elbow (L)',
    'Wrist (R)',
    'Wrist (L)',
    'Hip (R)',
    'Hip (L)',
    'Knee (R)',
    'Knee (L)',
    'Ankle (R)',
    'Ankle (L)',
    'Neck',
    'Spine',
    'Jaw',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 16),

        // Selected sites display as tags
        if (selectedSites.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selectedSites.map((site) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F4FD),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(secondaryColor)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      site,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        List<String> newSelection = List.from(selectedSites);
                        newSelection.remove(site);
                        onSelectionChanged(newSelection);
                      },
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Color(secondaryColor),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],

        // Joint selection grid
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0x1AA9A9A9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEBEBEB)),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _jointOptions.length,
            itemBuilder: (context, index) {
              final joint = _jointOptions[index];
              final isSelected = selectedSites.contains(joint);

              return GestureDetector(
                onTap: () {
                  List<String> newSelection = List.from(selectedSites);
                  if (isSelected) {
                    newSelection.remove(joint);
                  } else {
                    newSelection.add(joint);
                  }
                  onSelectionChanged(newSelection);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFE8F4FD) : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? const Color(secondaryColor)
                          : const Color(0xFFEBEBEB),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      joint,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: isSelected
                            ? const Color(secondaryColor)
                            : const Color(primaryColor),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ROM Input Widget for each selected site
class ROMInputWidget extends StatelessWidget {
  final String site;
  final Map<String, String>? romData;
  final ValueChanged<Map<String, String>> onROMChanged;

  const ROMInputWidget({
    super.key,
    required this.site,
    this.romData,
    required this.onROMChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Controllers must not be recreated on each parent rebuild (that resets the
    // cursor after one digit). Use initialValue so multi-digit degrees work.

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Affected ROM',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    initialValue: romData?['affectedROM'] ?? '',
                    keyboardType: TextInputType.number,
                    inputFormatters: kDegreeInputFormatters,
                    validator: degreeValidator,
                    decoration: InputDecoration(
                      hintText: 'Specify in degrees',
                      hintStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                        letterSpacing: -0.32,
                        color: Color(0xFF939393),
                      ),
                      filled: true,
                      fillColor: Color(0x1aA9A9A9),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFFEBEBEB),
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFFEBEBEB),
                          width: 1,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      final currentData = Map<String, String>.from(
                        romData ?? {},
                      );
                      currentData['affectedROM'] = value;
                      onROMChanged(currentData);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Compared',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    initialValue: romData?['compared'] ?? '',
                    keyboardType: TextInputType.number,
                    inputFormatters: kDegreeInputFormatters,
                    validator: degreeValidator,
                    decoration: InputDecoration(
                      hintText: 'Specify in degrees',
                      hintStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                        letterSpacing: -0.32,
                        color: Color(0xFF939393),
                      ),
                      filled: true,
                      fillColor: Color(0x1aA9A9A9),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFFEBEBEB),
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFFEBEBEB),
                          width: 1,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      final currentData = Map<String, String>.from(
                        romData ?? {},
                      );
                      currentData['compared'] = value;
                      onROMChanged(currentData);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
      ],
    );
  }
}
