import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_bloc.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_event.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_state.dart';
import 'package:therayu_user/components/form_components.dart';
import 'package:therayu_user/components/step_indicator.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/create_user_profile.dart';
import 'package:therayu_user/utils/colors.dart';

class PatientProfileStep3Medical extends StatefulWidget {
  const PatientProfileStep3Medical({super.key});

  @override
  State<PatientProfileStep3Medical> createState() =>
      _PatientProfileStep3MedicalState();
}

class _PatientProfileStep3MedicalState
    extends State<PatientProfileStep3Medical> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _bloodGroupController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _bmiController;
  late TextEditingController _medicationController;
  late TextEditingController _surgeriesController;

  static const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void initState() {
    super.initState();
    final state = context.read<PatientProfileBloc>().state;

    if (state is PatientProfileLoaded) {
      final data = state.data;
      _bloodGroupController = TextEditingController(text: data.bloodGroup ?? '');
      _heightController = TextEditingController(
          text: data.heightCm != null ? data.heightCm!.toStringAsFixed(0) : '');
      _weightController = TextEditingController(
          text: data.weightKg != null ? data.weightKg!.toStringAsFixed(0) : '');
      _bmiController = TextEditingController(
          text: data.bmi != null ? data.bmi!.toStringAsFixed(1) : '');
      _medicationController =
          TextEditingController(text: data.currentMedication ?? '');
      _surgeriesController =
          TextEditingController(text: data.pastSurgeries ?? '');
    } else {
      _bloodGroupController = TextEditingController();
      _heightController = TextEditingController();
      _weightController = TextEditingController();
      _bmiController = TextEditingController();
      _medicationController = TextEditingController();
      _surgeriesController = TextEditingController();
    }

    _heightController.addListener(_calculateBMI);
    _weightController.addListener(_calculateBMI);
    // Classify any pre-filled BMI so the label shows on load.
    final existingBmi = double.tryParse(_bmiController.text);
    if (existingBmi != null && existingBmi > 0) _classifyBmi(existingBmi);
  }

  @override
  void dispose() {
    _bloodGroupController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _bmiController.dispose();
    _medicationController.dispose();
    _surgeriesController.dispose();
    super.dispose();
  }

  String _bmiCategory = '';
  Color _bmiCategoryColor = const Color(0xFF6B7280);

  void _calculateBMI() {
    final height = double.tryParse(_heightController.text);
    final weight = double.tryParse(_weightController.text);
    if (height != null && weight != null && height > 0) {
      final heightM = height / 100;
      final bmi = weight / (heightM * heightM);
      setState(() {
        _bmiController.text = bmi.toStringAsFixed(1);
        _classifyBmi(bmi);
      });
    }
  }

  /// Classify BMI per the CDC ranges (matches the client's BMI chart).
  /// Stores a stable code; the localized label is resolved in build().
  void _classifyBmi(double bmi) {
    if (bmi < 18.5) {
      _bmiCategory = 'underweight';
      _bmiCategoryColor = const Color(0xFFF59E0B);
    } else if (bmi < 25.0) {
      _bmiCategory = 'healthy';
      _bmiCategoryColor = const Color(0xFF16A34A);
    } else if (bmi < 30.0) {
      _bmiCategory = 'overweight';
      _bmiCategoryColor = const Color(0xFFF59E0B);
    } else if (bmi < 35.0) {
      _bmiCategory = 'obese1';
      _bmiCategoryColor = const Color(0xFFDC2626);
    } else if (bmi < 40.0) {
      _bmiCategory = 'obese2';
      _bmiCategoryColor = const Color(0xFFDC2626);
    } else {
      _bmiCategory = 'obese3';
      _bmiCategoryColor = const Color(0xFFB91C1C);
    }
  }

  String _bmiCategoryText(AppLocalizations t) {
    switch (_bmiCategory) {
      case 'underweight':
        return t.bmiUnderweight;
      case 'healthy':
        return t.bmiHealthyWeight;
      case 'overweight':
        return t.bmiOverweight;
      case 'obese1':
        return t.bmiObese1;
      case 'obese2':
        return t.bmiObese2;
      case 'obese3':
        return t.bmiObese3;
      default:
        return '';
    }
  }

  void _onSubmit() {
    final bloc = context.read<PatientProfileBloc>();
    bloc.add(
      UpdateMedicalInfo(
        UserProfileData(
          bloodGroup: _bloodGroupController.text.trim().isEmpty
              ? null
              : _bloodGroupController.text.trim(),
          heightCm: double.tryParse(_heightController.text),
          weightKg: double.tryParse(_weightController.text),
          bmi: double.tryParse(_bmiController.text),
          currentMedication: _medicationController.text.trim().isEmpty
              ? null
              : _medicationController.text.trim(),
          pastSurgeries: _surgeriesController.text.trim().isEmpty
              ? null
              : _surgeriesController.text.trim(),
        ),
      ),
    );
    bloc.add(SubmitProfile(context: context));
  }

  void _onBack() => context.read<PatientProfileBloc>().add(GoToStep(1));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(primaryColor)),
          onPressed: _onBack,
        ),
        actions: [
          TextButton(
            onPressed: _onSubmit,
            child: Text(
              t.onboardSkip,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                color: Color(primaryColor),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            StepIndicator(
              currentStep: 3,
              totalSteps: 3,
              onStepTapped: (stepIndex) =>
                  context.read<PatientProfileBloc>().add(GoToStep(stepIndex)),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.medicalBackground,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.medicalBackgroundSub,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 24),

                    // Blood Group
                    Text(t.epBloodGroup,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(primaryColor))),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _bloodGroups.contains(_bloodGroupController.text)
                          ? _bloodGroupController.text
                          : null,
                      hint: Text(t.epBloodGroupHint,
                          style: const TextStyle(color: Colors.grey, fontSize: 14)),
                      items: _bloodGroups
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _bloodGroupController.text = v ?? ''),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Color(secondaryColor))),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: LabeledTextField(
                            label: t.epHeightCm,
                            controller: _heightController,
                            hint: '160',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: LabeledTextField(
                            label: t.epWeightKg,
                            controller: _weightController,
                            hint: '60',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // BMI — read-only, auto-calculated
                    Text(t.bmiAutoCalc,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(primaryColor))),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _bmiController,
                      enabled: false,
                      style: const TextStyle(fontSize: 14, color: Color(primaryColor)),
                      decoration: InputDecoration(
                        hintText: t.bmiHint,
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFFF0F0F0),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Color(0xFFE0E0E0))),
                      ),
                    ),
                    if (_bmiCategory.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _bmiCategoryColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.monitor_heart_outlined,
                                size: 16, color: _bmiCategoryColor),
                            const SizedBox(width: 6),
                            Text(
                              t.bmiCategoryLabel(_bmiCategoryText(t)),
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: _bmiCategoryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    LabeledTextField(
                      label: t.currentMedication,
                      controller: _medicationController,
                      hint: t.currentMedicationHint,
                    ),
                    const SizedBox(height: 16),

                    LabeledTextField(
                      label: t.pastSurgeries,
                      controller: _surgeriesController,
                      hint: t.pastSurgeriesHint,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Bottom action buttons
            Container(
              color: Colors.white,
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom + 16,
                top: 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _onBack,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        side: const BorderSide(color: Color(secondaryColor)),
                      ),
                      child: Text(t.back,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              color: Color(secondaryColor))),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _onSubmit,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(secondaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(t.completeProfile,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
