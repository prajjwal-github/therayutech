import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_event.dart';
import 'package:therayu_user/blocs/lab/lab_state.dart';
import 'package:therayu_user/models/lab/lab_model.dart';
import 'package:therayu_user/models/lab/lab_test_model.dart';
import 'package:therayu_user/utils/colors.dart';

class LabTestsScreen extends StatefulWidget {
  const LabTestsScreen({super.key});

  @override
  State<LabTestsScreen> createState() => _LabTestsScreenState();
}

class _LabTestsScreenState extends State<LabTestsScreen> {
  LabModel? _lab;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _lab = args?['lab'] as LabModel?;
  }

  void _goToBooking(BuildContext context, List<LabTestModel> selected) {
    if (selected.isEmpty) return;
    Navigator.pushNamed(
      context,
      'lab_booking',
      arguments: {
        'lab': _lab,
        'selectedTests': selected,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          _lab?.name ?? 'Lab Tests',
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<LabBloc, LabState>(
        builder: (context, state) {
          if (state is LabTestsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LabTestsError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
                  const SizedBox(height: 12),
                  const Text("Couldn't load tests. Please try again.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      if (_lab != null) {
                        context.read<LabBloc>().add(LoadLabTests(_lab!.id));
                      }
                    },
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(secondaryColor)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is LabTestsLoaded) {
            final lab = state.lab;
            final tests = state.tests;
            final selected = tests.where((t) => t.isSelected).toList();

            return Column(
              children: [
                // Breadcrumb
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Text(
                        'Lab Tests > ${lab.name}',
                        style: TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Test list
                Expanded(
                  child: tests.isEmpty
                      ? const Center(
                          child: Text('No tests available.',
                              style: TextStyle(color: Colors.grey)),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: tests.length,
                          separatorBuilder: (ctx, i) =>
                              const SizedBox(height: 12),
                          itemBuilder: (ctx, i) => _TestCard(
                            test: tests[i],
                            labName: lab.name,
                            onToggle: () => context
                                .read<LabBloc>()
                                .add(ToggleLabTest(tests[i])),
                          ),
                        ),
                ),
                // Bottom action bar
                if (selected.isNotEmpty)
                  _BottomBar(
                    selected: selected,
                    onBook: () => _goToBooking(context, selected),
                  ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  final LabTestModel test;
  final String labName;
  final VoidCallback onToggle;

  const _TestCard({
    required this.test,
    required this.labName,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    // Figma shows ~50% off: compute original as price * 2
    final original = test.price * 2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(primaryColor).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Blood drop icon
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: const Color(secondaryColor).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.water_drop,
                  color: Color(secondaryColor),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      test.testName,
                      style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      labName,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              // Checkbox
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 24,
                  width: 24,
                  decoration: BoxDecoration(
                    color: test.isSelected
                        ? const Color(activeColor)
                        : Colors.transparent,
                    border: Border.all(
                      color: test.isSelected
                          ? const Color(activeColor)
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: test.isSelected
                      ? const Icon(Icons.check,
                          size: 16, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Price row
          Row(
            children: [
              Text(
                '₹${test.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(primaryColor),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '₹${original.toStringAsFixed(0)}',
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 13,
                  color: Colors.grey.shade400,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '50% OFF',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Info bar
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8EE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _InfoChip(
                      label: 'Fasting',
                      value: test.description?.contains('fast') == true
                          ? 'Yes'
                          : 'No'),
                ),
                Container(width: 1, height: 28, color: Colors.grey.shade300),
                const Expanded(child: _InfoChip(label: 'Sample', value: 'Blood')),
                Container(width: 1, height: 28, color: Colors.grey.shade300),
                const Expanded(child: _InfoChip(label: 'Report', value: '24 hrs')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 10,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(primaryColor),
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  final List<LabTestModel> selected;
  final VoidCallback onBook;

  const _BottomBar({required this.selected, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final total = selected.fold<double>(0, (sum, t) => sum + t.price);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(primaryColor).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${selected.length} test${selected.length == 1 ? '' : 's'} selected  •  ₹${total.toStringAsFixed(0)}',
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: onBook,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Book Appointment',
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
