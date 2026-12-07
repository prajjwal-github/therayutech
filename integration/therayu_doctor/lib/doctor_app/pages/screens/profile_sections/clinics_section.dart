import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_states.dart';
import 'package:therayu_doctor/doctor_app/components/add_clinic_popup.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// CR1 — Clinics / practice locations. Reuses AddClinicPopup (same flow as
/// registration step 3) and saves the selected affiliations by id.
class ClinicsSection extends StatefulWidget {
  const ClinicsSection({super.key});

  @override
  State<ClinicsSection> createState() => _ClinicsSectionState();
}

class _ClinicsSectionState extends State<ClinicsSection> {
  final List<Affiliation> _clinics = [];
  bool _prefilled = false;
  bool _saving = false;

  Future<void> _addClinic() async {
    final result = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(builder: (_) => const AddClinicPopup()),
    );
    if (result != null && mounted) {
      setState(() {
        if (!_clinics.any((c) => c.id == result['id'])) {
          _clinics.add(Affiliation(
            id: result['id'],
            name: result['name'] ?? '',
            city: result['city'] ?? '',
          ));
        }
      });
    }
  }

  void _save(BuildContext context) {
    if (_clinics.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one clinic before saving.')),
      );
      return;
    }
    setState(() => _saving = true);
    context
        .read<PhysioProfileBloc>()
        .add(UpdateProfile(UpdateDoctorProfileData(affiliations: _clinics)));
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
            title: const Text('Clinics',
                style: TextStyle(
                    color: Color(primaryColor),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 18)),
          ),
          body: BlocConsumer<PhysioProfileBloc, PhysioProfileState>(
            listener: (context, state) {
              if (state is PhysioProfileLoaded && !_prefilled) {
                // Seed from the doctor's existing clinics using their REAL
                // affiliation ids (from `address`), so removing one and saving
                // actually unlinks it. Previously placeholder negative ids made
                // the save fail and deletions never took effect.
                final existing = state.profileData.address ?? [];
                for (final item in existing) {
                  if (item is Map) {
                    final id = item['id'];
                    if (id is int) {
                      _clinics.add(Affiliation(
                        id: id,
                        name: (item['clinicName'] ?? '').toString(),
                        city: (item['city'] ?? '').toString(),
                      ));
                    }
                  }
                }
                _prefilled = true;
                setState(() {});
              } else if (state is PhysioProfileSaveSuccess) {
                setState(() => _saving = false);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Clinics updated.')));
                Navigator.of(context).pop(true);
              } else if (state is PhysioProfileSaveError) {
                setState(() => _saving = false);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Couldn't save clinics. Please try again.")));
              }
            },
            builder: (context, state) {
              if (state is PhysioProfileLoading && !_prefilled) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_clinics.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: Text('No clinics added yet.',
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: Color(0xFF939393))),
                            ),
                          ),
                        ..._clinics.map((c) => Card(
                              elevation: 0,
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: const Icon(Icons.local_hospital_outlined,
                                    color: Color(0xFF35A5B1)),
                                title: Text(c.name,
                                    style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                                subtitle: Text(c.city,
                                    style: const TextStyle(
                                        fontFamily: 'Poppins', fontSize: 12)),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () =>
                                      setState(() => _clinics.remove(c)),
                                ),
                              ),
                            )),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _addClinic,
                          icon: const Icon(Icons.add),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF35A5B1),
                            side: const BorderSide(color: Color(0xFF35A5B1)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          label: const Text('Add Clinic',
                              style: TextStyle(fontFamily: 'Poppins')),
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
