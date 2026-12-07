import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_states.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Shared chrome for a single Edit-Profile section (CR1).
///
/// Every section loads the same profile, prefills its own controllers once,
/// and saves only its own fields. `saveDoctorProfile` omits null fields, so a
/// section save never clobbers the fields owned by another section.
class ProfileSectionShell extends StatefulWidget {
  final String title;

  /// Fill this section's controllers from the loaded profile. Called once.
  final void Function(PhysioProfile profile) onPrefill;

  /// Build the payload for THIS section only — leave every other field null.
  final UpdateDoctorProfileData Function() buildPayload;

  /// The section's form fields.
  final List<Widget> Function(BuildContext context) fields;

  /// Optional gate run before saving (e.g. bank re-confirmation).
  /// Return false to abort the save.
  final Future<bool> Function()? confirmBeforeSave;

  const ProfileSectionShell({
    super.key,
    required this.title,
    required this.onPrefill,
    required this.buildPayload,
    required this.fields,
    this.confirmBeforeSave,
  });

  @override
  State<ProfileSectionShell> createState() => _ProfileSectionShellState();
}

class _ProfileSectionShellState extends State<ProfileSectionShell> {
  final _formKey = GlobalKey<FormState>();
  bool _prefilled = false;
  bool _saving = false;

  Future<void> _save(BuildContext context) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.confirmBeforeSave != null) {
      final ok = await widget.confirmBeforeSave!();
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    if (!context.mounted) return;
    context.read<PhysioProfileBloc>().add(UpdateProfile(widget.buildPayload()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PhysioProfileBloc()..add(LoadPhysioProfile()),
      child: Builder(builder: (context) {
        return Scaffold(
          backgroundColor: const Color(0xFFF6F8F9),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            iconTheme: const IconThemeData(color: Color(primaryColor)),
            title: Text(widget.title,
                style: const TextStyle(
                    color: Color(primaryColor),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 18)),
          ),
          body: BlocConsumer<PhysioProfileBloc, PhysioProfileState>(
            listener: (context, state) {
              if (state is PhysioProfileLoaded && !_prefilled) {
                widget.onPrefill(state.profileData);
                _prefilled = true;
                setState(() {});
              } else if (state is PhysioProfileSaveSuccess) {
                setState(() => _saving = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${widget.title} updated.')),
                );
                Navigator.of(context).pop(true);
              } else if (state is PhysioProfileSaveError) {
                setState(() => _saving = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Couldn't save changes. Please try again.")),
                );
              }
            },
            builder: (context, state) {
              if (state is PhysioProfileLoading && !_prefilled) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...widget.fields(context),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: _saving ? null : () => _save(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF35A5B1),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Save Changes',
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      }),
    );
  }
}
