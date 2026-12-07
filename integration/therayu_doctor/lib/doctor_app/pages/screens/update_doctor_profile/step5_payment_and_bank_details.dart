import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_state.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/services/doctor_services.dart';

class Step5PaymentAndBankDetails extends StatefulWidget {
  const Step5PaymentAndBankDetails({super.key});

  @override
  State<Step5PaymentAndBankDetails> createState() =>
      _Step5PaymentAndBankDetailsState();
}

class _Step5PaymentAndBankDetailsState
    extends State<Step5PaymentAndBankDetails> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _bankAccountHolderNameController;
  late TextEditingController _bankAccountNumberController;
  late TextEditingController _ifscCodeController;
  late TextEditingController _panNumberController;

  final labelColor = Color(0xFF6F7482);

  @override
  void initState() {
    super.initState();
    final state = context.read<UpdateDoctorProfileBloc>().state;
    if (state is UpdateDoctorProfileLoaded) {
      final data = state.data;
      _bankAccountHolderNameController = TextEditingController(
        text: data.accountHolder,
      );
      _bankAccountNumberController = TextEditingController(
        text: data.accountNumber,
      );
      _ifscCodeController = TextEditingController(text: data.ifsc);
      _panNumberController = TextEditingController(text: data.panCardNumber);
    } else {
      _bankAccountHolderNameController = TextEditingController();
      _bankAccountNumberController = TextEditingController();
      _ifscCodeController = TextEditingController();
      _panNumberController = TextEditingController();
    }
    // The registration bloc starts empty, so a bank account saved earlier would
    // show blank here — pull it from the saved profile so it pre-fills on
    // reopen (was the reported "bank not saving": it saved, just never showed).
    _prefillBankFromServer();
  }

  Future<void> _prefillBankFromServer() async {
    try {
      final p = await DoctorServices().getDoctorProfile();
      if (!mounted) return;
      // Only fill fields still empty, so an in-progress edit is never clobbered.
      setState(() {
        if (_bankAccountHolderNameController.text.trim().isEmpty &&
            (p.accountHolder ?? '').isNotEmpty) {
          _bankAccountHolderNameController.text = p.accountHolder!;
        }
        if (_bankAccountNumberController.text.trim().isEmpty &&
            (p.accountNumber ?? '').isNotEmpty) {
          _bankAccountNumberController.text = p.accountNumber!;
        }
        if (_ifscCodeController.text.trim().isEmpty &&
            (p.ifsc ?? '').isNotEmpty) {
          _ifscCodeController.text = p.ifsc!;
        }
        if (_panNumberController.text.trim().isEmpty &&
            (p.panCardNumber ?? '').isNotEmpty) {
          _panNumberController.text = p.panCardNumber!;
        }
      });
    } catch (_) {
      // Best-effort pre-fill; ignore failures (e.g. offline / not yet saved).
    }
  }

  @override
  void dispose() {
    _bankAccountHolderNameController.dispose();
    _bankAccountNumberController.dispose();
    _ifscCodeController.dispose();
    _panNumberController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<UpdateDoctorProfileBloc>();
      // update the data
      bloc.add(
        UpdatePaymentAndBankDetails(
          UpdateDoctorProfileData(
            accountHolder: _bankAccountHolderNameController.text,
            accountNumber: _bankAccountNumberController.text,
            ifsc: _ifscCodeController.text,
            panCardNumber: _panNumberController.text.trim(),
          ),
        ),
      );
      // call save doctor profile api
      bloc.add(const SendDataToServer());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateDoctorProfileBloc, UpdateDoctorProfileState>(
      listener: (context, state) {
        if (state is UpdateDoctorProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: BlocBuilder<UpdateDoctorProfileBloc, UpdateDoctorProfileState>(
        buildWhen: (prev, curr) =>
            curr is UpdateDoctorProfileLoading || curr is UpdateDoctorProfileLoaded || curr is UpdateDoctorProfileError,
        builder: (context, state) {
          final isLoading = state is UpdateDoctorProfileLoading;
          return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: Column(
            children: [
              // progress steps
              StepIndicator(
                currentStep: 5,
                totalSteps: 5,
                onStepTapped: (stepIndex) {
                  context.read<UpdateDoctorProfileBloc>().add(
                    GoToStep(stepIndex),
                  );
                },
              ),
              // body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //title
                      StepHeader(title: 'Payment & Bank Details'),
                      const SizedBox(height: 8),
                      const Text(
                        'Optional — needed only to receive payouts. You can '
                        'finish now and add these later from your profile.',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: Color(0xFF6F7482),
                        ),
                      ),
                      const SizedBox(height: 30),
                      //body
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x170A3547),
                              offset: Offset(-3, 0),
                              blurRadius: 18,
                            ),
                            BoxShadow(
                              color: Color(0x170A3547),
                              offset: Offset(3, 4),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                        child: Column(
                          spacing: 20,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(),
                            // Bank details are OPTIONAL — a doctor can finish
                            // registration and add them later, before payouts.
                            // Each field is only format-checked if filled in.
                            // Name
                            lableTextFormFieldComponent(
                              label: "Bank Account Holder Name",
                              hint: "Enter Name",
                              controller: _bankAccountHolderNameController,
                              isRequired: false,
                            ),

                            // Number
                            lableTextFormFieldComponent(
                              label: "Bank Account Number",
                              hint: "Enter Account Number",
                              controller: _bankAccountNumberController,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                if (!RegExp(r'^\d{9,18}$')
                                    .hasMatch(value.trim())) {
                                  return 'Enter a valid account number (9–18 digits)';
                                }
                                return null;
                              },
                            ),
                            // IFSC
                            lableTextFormFieldComponent(
                              label: "IFSC Code",
                              hint: "e.g. SBIN0001234",
                              controller: _ifscCodeController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$')
                                    .hasMatch(value.trim().toUpperCase())) {
                                  return 'Enter a valid IFSC code (e.g. SBIN0001234)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            // PAN — moved here from step 2 (CR #20). Optional.
                            lableTextFormFieldComponent(
                              label: "PAN Number",
                              hint: "ABCDE1234F",
                              controller: _panNumberController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                if (!RegExp(r'^[A-Za-z]{5}[0-9]{4}[A-Za-z]{1}$')
                                    .hasMatch(value.trim())) {
                                  return 'Enter a valid PAN (ABCDE1234F)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomButton(
                  text: isLoading ? 'Saving...' : 'Finish',
                  height: 36,
                  width: 304,
                  onPressed: isLoading ? () {} : _onNext,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.0,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
        },
      ),
    );
  }
}
