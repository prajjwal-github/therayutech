import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_bloc.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_event.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_state.dart';
import 'package:therayu_doctor/yoga_app/models/yoga_profile_data.dart';

class Step3PaymentDetails extends StatefulWidget {
  const Step3PaymentDetails({super.key});

  @override
  State<Step3PaymentDetails> createState() => _Step3PaymentDetailsState();
}

class _Step3PaymentDetailsState extends State<Step3PaymentDetails> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _accountHolderController;
  late TextEditingController _accountNumberController;
  late TextEditingController _ifscController;
  late TextEditingController _panNumberController;

  @override
  void initState() {
    super.initState();
    final state = context.read<YogaProfileBloc>().state;
    if (state is YogaProfileLoaded) {
      final data = state.data;
      _accountHolderController = TextEditingController(
        text: data.accountHolder ?? '',
      );
      _accountNumberController = TextEditingController(
        text: data.accountNumber ?? '',
      );
      _ifscController = TextEditingController(text: data.ifsc ?? '');
      _panNumberController = TextEditingController(
        text: data.panCardNumber ?? '',
      );
    } else {
      _accountHolderController = TextEditingController();
      _accountNumberController = TextEditingController();
      _ifscController = TextEditingController();
      _panNumberController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    _panNumberController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    setState(() {});
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<YogaProfileBloc>();
      // update data
      bloc.add(
        UpdatePaymentDetails(
          YogaProfileData(
            accountHolder: _accountHolderController.text,
            accountNumber: _accountNumberController.text,
            ifsc: _ifscController.text,
            panCardNumber: _panNumberController.text,
          ),
        ),
      );
      // send data to server
      bloc.add(SendDataToServer(context: context));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, scrolledUnderElevation: 0),
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: SizedBox(
            child: Column(
              children: [
                // progress steps
                StepIndicator(
                  currentStep: 3,
                  totalSteps: 3,
                  onStepTapped: (stepIndex) {
                    context.read<YogaProfileBloc>().add(GoToStep(stepIndex));
                  },
                ),
                // body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 38),
                        //title
                        StepHeader(title: 'Verification & License Details'),
                        const SizedBox(height: 10),

                        //form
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

                              // Bank Account Holder Name
                              lableTextFormFieldComponent(
                                label: 'Bank Account Holder Name',
                                hint: 'Enter Name',
                                controller: _accountHolderController,
                                isRequired: true,
                              ),

                              // Bank Account Number
                              lableTextFormFieldComponent(
                                label: 'Bank Account Number',
                                hint: 'Enter Account Number',
                                controller: _accountNumberController,
                                isRequired: true,
                              ),

                              // IFSC Code
                              lableTextFormFieldComponent(
                                label: 'IFSC Code',
                                hint: 'Enter IFSC Code',
                                controller: _ifscController,
                                isRequired: true,
                              ),

                              // PAN Number
                              lableTextFormFieldComponent(
                                label: "PAN Number (India)",
                                hint: "Enter PAN Number (ABCDE1234F)",
                                validator: (value) {
                                  // Regular expression for PAN card validation
                                  RegExp regExp = RegExp(
                                    r'^[A-Za-z]{5}[0-9]{4}[A-Za-z]{1}$',
                                  );

                                  if (value?.isEmpty == true) {
                                    return "Required"; // PAN card number cannot be empty
                                  }
                                  if (!regExp.hasMatch(value ?? "")) {
                                    return "Please Enter valid PAN Number (ABCDE1234F)"; // Does not match the PAN card format
                                  }
                                  return null; // Valid PAN card number
                                },
                                controller: _panNumberController,
                                isRequired: true,
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                //bottom button
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: CustomButton(
                    text: 'Save and next',
                    height: 36,
                    width: 304,
                    onPressed: _onSubmit,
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
      ),
    );
  }
}
