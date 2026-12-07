import 'dart:async';

import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/exercise/exercise_library_model.dart';
import 'package:therayu_user/utils/colors.dart';

/// A simple step-by-step guided session for an exercise: a per-step timer
/// with play/pause and skip, plus a set counter. Works with any exercise —
/// steps are parsed from the exercise's `steps` text.
class GuidedExercisePlayerScreen extends StatefulWidget {
  final ExerciseLibraryModel exercise;
  const GuidedExercisePlayerScreen({super.key, required this.exercise});

  @override
  State<GuidedExercisePlayerScreen> createState() =>
      _GuidedExercisePlayerScreenState();
}

class _GuidedExercisePlayerScreenState
    extends State<GuidedExercisePlayerScreen> {
  static const int _stepSeconds = 30;

  late final List<String> _steps;
  int _index = 0;
  int _remaining = _stepSeconds;
  int _sets = 0;
  bool _running = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _steps = _parseSteps(widget.exercise.steps);
  }

  // Empty → the localized default is supplied at display time in build().
  int get _stepCount => _steps.isEmpty ? 1 : _steps.length;

  List<String> _parseSteps(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return [];
    }
    final parts = raw
        .split(RegExp(r'\r?\n|(?<=\.)\s+(?=\d+[\.\)])'))
        .map((s) => s.replaceFirst(RegExp(r'^\s*\d+[\.\)]\s*'), '').trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? [raw.trim()] : parts;
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 1) {
        _next(auto: true);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _next({bool auto = false}) {
    _timer?.cancel();
    if (_index >= _stepCount - 1) {
      // Completed one full pass through the steps = one set.
      setState(() {
        _sets++;
        _index = 0;
        _remaining = _stepSeconds;
        _running = false;
      });
      if (auto) _celebrate();
      return;
    }
    setState(() {
      _index++;
      _remaining = _stepSeconds;
    });
    if (auto && _running) _toggle(); // keep running into next step
  }

  void _prev() {
    _timer?.cancel();
    setState(() {
      if (_index > 0) _index--;
      _remaining = _stepSeconds;
      _running = false;
    });
  }

  void _celebrate() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(secondaryColor),
        content: Text(AppLocalizations.of(context).setComplete('$_sets')),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final steps = _steps.isEmpty ? [t.defaultStep] : _steps;
    final progress = (_stepSeconds - _remaining) / _stepSeconds;
    return Scaffold(
      backgroundColor: const Color(primaryColor),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.exercise.name,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Sets + step counter
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _pill(t.setLabel('$_sets')),
                  _pill(t.stepLabel('${_index + 1}', '$_stepCount')),
                ],
              ),
              const Spacer(),
              // Timer ring
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(
                          Color(secondaryColor)),
                    ),
                    Center(
                      child: Text(
                        '$_remaining',
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontWeight: FontWeight.w700,
                          fontSize: 64,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Current step text
              Text(
                steps[_index],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 16,
                  height: 1.5,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ctrlButton(Icons.skip_previous, _prev, small: true),
                  const SizedBox(width: 24),
                  _ctrlButton(
                    _running ? Icons.pause : Icons.play_arrow,
                    _toggle,
                  ),
                  const SizedBox(width: 24),
                  _ctrlButton(Icons.skip_next, () => _next(), small: true),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                t.exerciseDisclaimer,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.white,
          ),
        ),
      );

  Widget _ctrlButton(IconData icon, VoidCallback onTap, {bool small = false}) {
    final size = small ? 56.0 : 76.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: small ? Colors.white.withValues(alpha: 0.15)
              : const Color(secondaryColor),
        ),
        child: Icon(icon, color: Colors.white, size: small ? 28 : 38),
      ),
    );
  }
}
