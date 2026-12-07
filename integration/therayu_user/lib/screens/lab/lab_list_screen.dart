import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_event.dart';
import 'package:therayu_user/blocs/lab/lab_state.dart';
import 'package:therayu_user/models/lab/lab_model.dart';
import 'package:therayu_user/utils/colors.dart';

class LabListScreen extends StatefulWidget {
  const LabListScreen({super.key});

  @override
  State<LabListScreen> createState() => _LabListScreenState();
}

class _LabListScreenState extends State<LabListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _categoryLabel = 'Blood Tests';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _categoryLabel = args?['label'] as String? ?? 'Blood Tests';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LabModel> _filter(List<LabModel> labs) {
    if (_query.isEmpty) return labs;
    final q = _query.toLowerCase();
    return labs
        .where(
          (l) =>
              l.name.toLowerCase().contains(q) ||
              (l.city?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text(
          'Services Categories',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search labs...',
                hintStyle: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 13,
                  color: Colors.grey.shade400,
                ),
                prefixIcon: const Icon(Icons.search, color: Color(secondaryColor)),
                filled: true,
                fillColor: const Color(0xFFF5F7F9),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Lab Tests > $_categoryLabel',
              style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<LabBloc, LabState>(
              builder: (context, state) {
                if (state is LabListLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is LabListError) {
                  return _ErrorView(
                    message: "Couldn't load labs. Please try again.",
                    onRetry: () =>
                        context.read<LabBloc>().add(LoadLabs()),
                  );
                }
                if (state is LabListLoaded) {
                  final labs = _filter(state.labs);
                  if (labs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No labs found.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: const Color(secondaryColor),
                    onRefresh: () async =>
                        context.read<LabBloc>().add(LoadLabs()),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: labs.length,
                      separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _LabCard(
                        lab: labs[i],
                        onTap: () {
                          context
                              .read<LabBloc>()
                              .add(LoadLabTests(labs[i].id));
                          Navigator.pushNamed(
                            context,
                            'lab_tests',
                            arguments: {'labId': labs[i].id, 'lab': labs[i]},
                          );
                        },
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LabCard extends StatelessWidget {
  final LabModel lab;
  final VoidCallback onTap;

  const _LabCard({required this.lab, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final initials = lab.name.isNotEmpty ? lab.name[0].toUpperCase() : 'L';
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(secondaryColor).withValues(alpha: 0.15),
              child: Text(
                initials,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  color: Color(secondaryColor),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lab.name,
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(primaryColor),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(activeColor).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              size: 12,
                              color: Color(activeColor),
                            ),
                            const SizedBox(width: 3),
                            const Text(
                              '4.5',
                              style: TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(primaryColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (lab.city != null) ...[
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: lab.fullAddress.isNotEmpty
                          ? lab.fullAddress
                          : lab.city!,
                    ),
                    const SizedBox(height: 3),
                  ],
                  _InfoRow(
                    icon: Icons.access_time_outlined,
                    text: '7:00 AM – 9:00 PM',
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 11,
              color: Colors.grey.shade500,
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor)),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
