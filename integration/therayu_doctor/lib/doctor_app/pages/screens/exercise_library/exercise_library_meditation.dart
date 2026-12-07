import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_details.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_library.dart';

class ExerciseLibraryMeditation extends StatelessWidget {
  const ExerciseLibraryMeditation({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExerciseLibraryBloc, ExerciseLibraryState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
              child: Row(
                children: [
                  Expanded(
                    child: EqualWidthChip(
                      label: "Pranayama",
                      selected: state.selectedMeditationType == "Pranayama",
                      onTap: () => context.read<ExerciseLibraryBloc>().add(
                        FilterMeditationsByTypeEvent("Pranayama"),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: EqualWidthChip(
                      label: "Asana",
                      selected: state.selectedMeditationType == "Asana",
                      onTap: () => context.read<ExerciseLibraryBloc>().add(
                        FilterMeditationsByTypeEvent("Asana"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.isMeditationsLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 40),
                              const SizedBox(height: 12),
                              const Text(
                                "Couldn't load meditations. Please try again.",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey, fontFamily: 'Poppins', fontSize: 13),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => context.read<ExerciseLibraryBloc>().add(LoadMeditationsEvent()),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : state.filteredMeditations.isEmpty
                      ? const Center(child: Text("No meditations found", style: TextStyle(color: Colors.grey, fontFamily: 'Poppins')))
                      : GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1.3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: state.filteredMeditations.length,
                          itemBuilder: (context, index) {
                            final meditation = state.filteredMeditations[index];
                            final id = 'meditation:${meditation.id}';
                            final isSelected = state.selectedExerciseIds.contains(id);
                            return ExerciseCard(
                              title: meditation.name,
                              duration: meditation.durationLabel,
                              reps: '',
                              imageUrl: meditation.imageUrl,
                              selected: isSelected,
                              onToggleSelected: () => context.read<ExerciseLibraryBloc>().add(
                                ToggleExerciseSelectionEvent(id),
                              ),
                              onInfoTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ExerciseDetails(meditation: meditation),
                                ),
                              ),
                              flexCount: 4,
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}

class EqualWidthChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const EqualWidthChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xfb3FA5B1)
              : const Color.fromRGBO(63, 165, 177, 0.1),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xfb3FA5B1), width: 1),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            fontFamily: "Poppins",
            color: selected ? Colors.white : const Color(0xff3FA5B1),
          ),
        ),
      ),
    );
  }
}
