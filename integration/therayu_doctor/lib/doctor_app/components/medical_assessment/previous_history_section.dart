import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Structured Previous-History intake (Previous History Assessment.docx):
/// 1) Previous Medical History, 2) Previous Surgical History,
/// 3) Current Medications — each a multi-select checklist, plus "since"
/// durations, additional-medications and drug-allergies free text.
///
/// Fully controlled: the parent owns the values and is notified via callbacks.
class PreviousHistorySection extends StatelessWidget {
  final List<String> medicalConditions;
  final String medicalSince;
  final List<String> surgicalProcedures;
  final String surgicalSince;
  final List<String> currentMedications;
  final String additionalMedications;
  final String drugAllergies;

  final ValueChanged<List<String>> onMedicalConditionsChanged;
  final ValueChanged<String> onMedicalSinceChanged;
  final ValueChanged<List<String>> onSurgicalProceduresChanged;
  final ValueChanged<String> onSurgicalSinceChanged;
  final ValueChanged<List<String>> onCurrentMedicationsChanged;
  final ValueChanged<String> onAdditionalMedicationsChanged;
  final ValueChanged<String> onDrugAllergiesChanged;

  const PreviousHistorySection({
    super.key,
    required this.medicalConditions,
    required this.medicalSince,
    required this.surgicalProcedures,
    required this.surgicalSince,
    required this.currentMedications,
    required this.additionalMedications,
    required this.drugAllergies,
    required this.onMedicalConditionsChanged,
    required this.onMedicalSinceChanged,
    required this.onSurgicalProceduresChanged,
    required this.onSurgicalSinceChanged,
    required this.onCurrentMedicationsChanged,
    required this.onAdditionalMedicationsChanged,
    required this.onDrugAllergiesChanged,
  });

  static const List<String> medicalConditionOptions = [
    'Hypertension (High Blood Pressure)',
    'Diabetes Mellitus',
    'Hyperlipidemia (High Cholesterol)',
    'Coronary Artery Disease',
    'Congestive Heart Failure',
    'Myocardial Infarction (Heart Attack)',
    'Stroke / Transient Ischemic Attack (TIA)',
    'Asthma',
    'Chronic Obstructive Pulmonary Disease (COPD)',
    'Chronic Kidney Disease',
    'Thyroid Disorders',
    'Gastroesophageal Reflux Disease (GERD)',
    'Peptic Ulcer Disease',
    'Liver Disease',
    'Osteoarthritis',
    'Rheumatoid Arthritis',
    'Osteoporosis',
    'Depression',
    'Anxiety Disorder',
    'Dementia',
    'Seizure Disorder',
    'Tuberculosis',
    'Cancer / Malignancy',
  ];

  static const List<String> surgicalProcedureOptions = [
    'Appendectomy',
    'Cholecystectomy (Gallbladder Removal)',
    'Adenoidectomy',
    'Hernia Repair',
    'Cataract Extraction',
    'Hysterectomy',
    'Cesarean Section (C-Section)',
    'Coronary Artery Bypass Grafting (CABG)',
    'Coronary Angioplasty with Stent Placement',
    'Heart Valve Repair / Replacement',
    'Pacemaker Implantation',
    'Total Knee Replacement',
    'Total Hip Replacement',
    'Arthroscopic Knee Surgery',
    'Spinal Surgery',
    'Laminectomy',
    'Discectomy',
    'Thyroidectomy',
    'Mastectomy',
    'Lumpectomy',
    'Prostatectomy',
    'Nephrectomy',
    'Kidney Stone Removal Procedure',
    'Bowel Resection',
    'Colectomy',
    'Organ Transplant Surgery',
  ];

  static const List<String> currentMedicationOptions = [
    'Antihypertensive Medications',
    'Antidiabetic Medications',
    'Lipid-Lowering Medications',
    'Antiplatelet / Anticoagulant Medications',
    'Respiratory Medications',
    'Gastrointestinal Medications',
    'Pain Management Medications',
    'Thyroid Medications',
    'Psychiatric Medications',
    'Vitamin D',
    'Calcium Supplements',
    'Multivitamins',
  ];

  List<String> _toggled(List<String> current, String item, bool selected) {
    final next = List<String>.from(current);
    if (selected) {
      if (!next.contains(item)) next.add(item);
    } else {
      next.remove(item);
    }
    return next;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('1. Previous Medical History'),
        _checklist(
          options: medicalConditionOptions,
          selected: medicalConditions,
          onToggle: (item, sel) => onMedicalConditionsChanged(
              _toggled(medicalConditions, item, sel)),
        ),
        const SizedBox(height: 8),
        _sinceField(medicalSince, onMedicalSinceChanged),
        const SizedBox(height: 24),

        _sectionTitle('2. Previous Surgical History'),
        _checklist(
          options: surgicalProcedureOptions,
          selected: surgicalProcedures,
          onToggle: (item, sel) => onSurgicalProceduresChanged(
              _toggled(surgicalProcedures, item, sel)),
        ),
        const SizedBox(height: 8),
        _sinceField(surgicalSince, onSurgicalSinceChanged),
        const SizedBox(height: 24),

        _sectionTitle('3. Current Medications'),
        _checklist(
          options: currentMedicationOptions,
          selected: currentMedications,
          onToggle: (item, sel) => onCurrentMedicationsChanged(
              _toggled(currentMedications, item, sel)),
        ),
        const SizedBox(height: 12),
        _textField(
          label: 'Additional medications (if any)',
          value: additionalMedications,
          onChanged: onAdditionalMedicationsChanged,
          maxLines: 2,
        ),
        const SizedBox(height: 12),
        _textField(
          label: 'Drug allergies (if any)',
          value: drugAllergies,
          onChanged: onDrugAllergiesChanged,
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Color(primaryColor),
          ),
        ),
      );

  Widget _checklist({
    required List<String> options,
    required List<String> selected,
    required void Function(String item, bool selected) onToggle,
  }) {
    return Column(
      children: options.map((opt) {
        final isSel = selected.contains(opt);
        return InkWell(
          onTap: () => onToggle(opt, !isSel),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isSel ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 20,
                  color: isSel
                      ? const Color(secondaryColor)
                      : Colors.grey.shade400,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      opt,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sinceField(String value, ValueChanged<String> onChanged) =>
      _textField(label: 'Since (e.g. "2 years" / "6 months")', value: value, onChanged: onChanged);

  Widget _textField({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    int maxLines = 1,
  }) {
    final controller = TextEditingController(text: value);
    controller.selection =
        TextSelection.collapsed(offset: controller.text.length);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
            fontFamily: 'Poppins', fontSize: 13, color: Colors.grey.shade600),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}
