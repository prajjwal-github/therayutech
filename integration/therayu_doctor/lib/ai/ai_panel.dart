import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ai_call_controller.dart';
import 'ai_channel.dart';
import 'ai_theme.dart';
import 'pose_frame.dart';
import 'skeleton_painter.dart';
import 'skeleton_topology.dart';

/// ============================================================================
/// AI PANEL (doctor app)
/// ============================================================================
/// The doctor's full view of the patient's AI analysis during the call:
/// guidance, joint angles, range of motion, movement quality, symmetry,
/// clinical feedback, a rep counter and the controls.
/// ============================================================================
class AiPanel extends StatelessWidget {
  const AiPanel({super.key, required this.controller, this.scrollController});

  final AiCallController controller;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final frame = controller.latest;
        return DefaultTextStyle(
          style: AiText.body,
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
            children: [
              _Header(controller: controller),
              const SizedBox(height: AiGaps.md),
              _Controls(controller: controller),
              const SizedBox(height: AiGaps.md),
              _VoiceGuideCard(controller: controller),
              if (controller.enabled) ...[
                const SizedBox(height: AiGaps.md),
                if (frame == null)
                  _Card(
                    title: 'WAITING FOR THE PATIENT',
                    child: Text(_waitingText(controller), style: AiText.caption),
                  )
                else ...[
                  _GuidanceCard(frame: frame),
                  const SizedBox(height: AiGaps.sm),
                  _QualityCard(frame: frame),
                  const SizedBox(height: AiGaps.sm),
                  for (final group in HudLayout.groupsFor(frame.bodyMode)) ...[
                    _AnglesCard(frame: frame, group: group),
                    const SizedBox(height: AiGaps.sm),
                  ],
                  _RomCard(controller: controller, frame: frame),
                  const SizedBox(height: AiGaps.sm),
                  _RepsCard(controller: controller, frame: frame),
                  const SizedBox(height: AiGaps.sm),
                  _FeedbackCard(frame: frame),
                  const SizedBox(height: AiGaps.sm),
                  _Diagnostics(controller: controller, frame: frame),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  static String _waitingText(AiCallController c) {
    if (!c.channelOpen) {
      return 'The patient\'s app is not connected for AI yet. It connects once '
          'the call is up (the patient needs the updated app).';
    }
    return switch (c.patientState) {
      AiState.failed => 'The patient\'s app could not reach the AI server. '
          '${c.detail ?? ''}',
      AiState.reconnecting => 'Reconnecting to the AI server…',
      _ => 'Starting the AI on the patient\'s camera…',
    };
  }
}

// ----------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.controller});
  final AiCallController controller;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch ((controller.enabled, controller.patientState)) {
      (false, _) => ('Off', AiPalette.textMuted),
      (true, AiState.running) => ('Live', AiPalette.success),
      (true, AiState.failed) => ('Unavailable', AiPalette.danger),
      (true, AiState.reconnecting) => ('Reconnecting', AiPalette.warning),
      (true, _) => ('Starting', AiPalette.warning),
    };
    return Row(
      children: [
        const Icon(Icons.accessibility_new, color: AiPalette.accent, size: 20),
        const SizedBox(width: 8),
        const Text('AI analysis',
            style: TextStyle(
                color: AiPalette.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.6)),
          ),
          child: Text(label,
              style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ),
        const Spacer(),
        Switch(
          value: controller.enabled,
          activeThumbColor: AiPalette.accent,
          onChanged: controller.setEnabled,
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.controller});
  final AiCallController controller;

  @override
  Widget build(BuildContext context) {
    final on = controller.enabled;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<BodyMode>(
          showSelectedIcon: false,
          style: _segmentStyle,
          segments: [
            for (final m in BodyMode.values)
              ButtonSegment<BodyMode>(value: m, label: Text(m.shortLabel)),
          ],
          selected: <BodyMode>{controller.mode},
          onSelectionChanged: (s) => controller.setMode(s.first),
        ),
        FilterChip(
          label: const Text('Hands'),
          selected: controller.handsOn,
          onSelected: on ? controller.setHands : null,
          labelStyle: const TextStyle(color: AiPalette.textPrimary, fontSize: 12),
          backgroundColor: AiPalette.surfaceRaised,
          selectedColor: AiPalette.accent.withValues(alpha: 0.35),
          checkmarkColor: AiPalette.textPrimary,
          side: const BorderSide(color: AiPalette.border),
          tooltip: 'Finger tracking. Slower; only turn on when needed.',
        ),
        ActionChip(
          label: const Text('Reset ROM'),
          onPressed: on ? controller.resetRom : null,
          labelStyle: const TextStyle(color: AiPalette.textPrimary, fontSize: 12),
          backgroundColor: AiPalette.surfaceRaised,
          side: const BorderSide(color: AiPalette.border),
        ),
      ],
    );
  }

  static final ButtonStyle _segmentStyle = ButtonStyle(
    visualDensity: VisualDensity.compact,
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected)
          ? AiPalette.surface
          : AiPalette.textPrimary,
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected)
          ? AiPalette.accent
          : AiPalette.surfaceRaised,
    ),
    side: const WidgetStatePropertyAll(BorderSide(color: AiPalette.border)),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.tint, this.trailing});

  final String title;
  final Widget child;
  final Color? tint;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AiGaps.md),
      decoration: BoxDecoration(
        color: AiPalette.surfaceRaised,
        borderRadius: BorderRadius.circular(AiRadii.md),
        border: Border.all(color: AiPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(title,
                  style: AiText.cardHeader.copyWith(color: tint ?? AiPalette.accent)),
            ),
            ?trailing,
          ]),
          const SizedBox(height: AiGaps.sm),
          child,
        ],
      ),
    );
  }
}

class _GuidanceCard extends StatelessWidget {
  const _GuidanceCard({required this.frame});
  final PoseFrame frame;

  @override
  Widget build(BuildContext context) {
    final t = frame.telemetry;
    final ready = t.isReady;
    return _Card(
      title: 'GUIDANCE',
      tint: ready ? AiPalette.success : AiPalette.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.guidanceMessage, style: AiText.body),
          const SizedBox(height: 6),
          Text(
            '${t.cleanStatusBadge} · ${frame.detectedExercise}',
            style: AiText.caption,
          ),
        ],
      ),
    );
  }
}

class _QualityCard extends StatelessWidget {
  const _QualityCard({required this.frame});
  final PoseFrame frame;

  @override
  Widget build(BuildContext context) {
    final p = frame.physio;
    final q = p.movementQualityPct;
    final qColor = q >= 75
        ? AiPalette.success
        : (q >= 50 ? AiPalette.warning : AiPalette.danger);
    return _Card(
      title: 'MOVEMENT QUALITY · SYMMETRY · BALANCE',
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: CustomPaint(
              painter: QualityRingPainter(pct: q, color: qColor),
              child: Center(
                child: Text('${q.toStringAsFixed(0)}%',
                    style: AiText.value.copyWith(fontSize: 14)),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _statusRow('Symmetry', p.symmetryStatus, p.isSymmetric),
                const SizedBox(height: 6),
                _statusRow('Balance', p.cogShiftStatus, p.isBalanced),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusRow(String label, String value, bool good) {
    final waiting = value == 'WAITING';
    final color = waiting
        ? AiPalette.textMuted
        : (good ? AiPalette.success : AiPalette.warning);
    return Row(children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text('$label: ', style: AiText.label),
      Flexible(
        child: Text(value.replaceAll('_', ' '),
            style: AiText.value.copyWith(fontSize: 12, color: color),
            overflow: TextOverflow.ellipsis),
      ),
    ]);
  }
}

class _AnglesCard extends StatelessWidget {
  const _AnglesCard({required this.frame, required this.group});
  final PoseFrame frame;
  final HudGroup group;

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: group.title,
      tint: group.tint,
      child: Column(
        children: [
          for (final row in group.rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(child: Text(row.label, style: AiText.label)),
                Text(
                  frame.angleState(row.key).display,
                  style: AiText.value.copyWith(color: _valueColor(frame, row)),
                ),
              ]),
            ),
        ],
      ),
    );
  }

  static Color _valueColor(PoseFrame frame, AngleRow row) {
    final state = frame.angleState(row.key);
    final v = state.value;
    if (v == null) return AiPalette.textMuted;
    final max = row.normalMax;
    if (max != null && v > max) return AiPalette.warning;
    return AiPalette.textPrimary;
  }
}

class _RomCard extends StatelessWidget {
  const _RomCard({required this.controller, required this.frame});
  final AiCallController controller;
  final PoseFrame frame;

  @override
  Widget build(BuildContext context) {
    final rom = frame.physio.romSummary.entries.where((e) => e.value.hasData).toList();
    return _Card(
      title: 'RANGE OF MOTION (THIS CALL)',
      trailing: rom.isEmpty
          ? null
          : TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AiPalette.accent,
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.copy, size: 14),
              label: const Text('Copy', style: TextStyle(fontSize: 12)),
              onPressed: () async {
                await Clipboard.setData(
                    ClipboardData(text: controller.romSummaryText()));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('ROM copied. Paste it into the assessment.'),
                  ));
                }
              },
            ),
      child: rom.isEmpty
          ? const Text('Builds up as the patient moves.', style: AiText.caption)
          : Table(
              columnWidths: const {
                0: FlexColumnWidth(2.4),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
              },
              children: [
                const TableRow(children: [
                  Text('Joint', style: AiText.caption),
                  Text('Min', style: AiText.caption, textAlign: TextAlign.right),
                  Text('Max', style: AiText.caption, textAlign: TextAlign.right),
                  Text('Range', style: AiText.caption, textAlign: TextAlign.right),
                ]),
                for (final e in rom)
                  TableRow(children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(prettyAngleName(e.key), style: AiText.label),
                    ),
                    _num(e.value.min),
                    _num(e.value.max),
                    _num(e.value.sweep, color: AiPalette.accent),
                  ]),
              ],
            ),
    );
  }

  Widget _num(double v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text('${v.toStringAsFixed(0)}°',
            textAlign: TextAlign.right,
            style: AiText.value.copyWith(fontSize: 12, color: color)),
      );
}

class _RepsCard extends StatelessWidget {
  const _RepsCard({required this.controller, required this.frame});
  final AiCallController controller;
  final PoseFrame frame;

  @override
  Widget build(BuildContext context) {
    final options = <AngleRow>[
      for (final g in HudLayout.groupsFor(frame.bodyMode))
        for (final r in g.rows)
          if (!r.key.contains('symmetry') && r.key != 'balance_offset') r,
    ];
    final selected = controller.repKey;
    return _Card(
      title: 'REPETITIONS',
      child: Row(
        children: [
          Text('${controller.reps}',
              style: AiText.value.copyWith(fontSize: 26, height: 1)),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButton<String>(
              isExpanded: true,
              dropdownColor: AiPalette.surfaceRaised,
              value: options.any((o) => o.key == selected) ? selected : null,
              hint: const Text('Pick the joint to count', style: AiText.caption),
              style: AiText.label,
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o.key, child: Text(o.label)),
              ],
              onChanged: (key) {
                if (key != null) controller.startReps(key);
              },
            ),
          ),
          if (selected != null)
            IconButton(
              tooltip: 'Restart count',
              icon: const Icon(Icons.restart_alt, color: AiPalette.accent),
              onPressed: () => controller.startReps(selected),
            ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.frame});
  final PoseFrame frame;

  @override
  Widget build(BuildContext context) {
    final items = frame.physio.clinicalFeedback;
    return _Card(
      title: 'CLINICAL FEEDBACK',
      child: items.isEmpty
          ? const Text('No issues flagged.', style: AiText.caption)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final f in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $f', style: AiText.body),
                  ),
              ],
            ),
    );
  }
}

class _Diagnostics extends StatelessWidget {
  const _Diagnostics({required this.controller, required this.frame});
  final AiCallController controller;
  final PoseFrame frame;

  @override
  Widget build(BuildContext context) {
    final t = frame.telemetry;
    return Text(
      'Updates ${controller.resultsPerSecond.toStringAsFixed(0)}/s · '
      'AI ${t.inferMs.toStringAsFixed(0)} ms per frame · '
      'confidence ${t.overallConfidence.toStringAsFixed(0)}%',
      style: AiText.caption.copyWith(color: AiPalette.textMuted),
    );
  }
}

/// Voice guide on the patient's phone: on/off, alert sound, "Guide patient
/// now", and whether the patient is in the position the chosen view needs.
/// The view itself (Upper / Lower / Full, plus Hands) is chosen in [_Controls].
class _VoiceGuideCard extends StatelessWidget {
  const _VoiceGuideCard({required this.controller});
  final AiCallController controller;

  @override
  Widget build(BuildContext context) {
    final aiOn = controller.enabled;
    final guideOn = controller.guideOn;
    final frame = controller.latest;
    final inPosition = controller.patientInPosition;

    return _Card(
      title: 'VOICE GUIDE · PATIENT PHONE',
      trailing: Switch(
        value: guideOn,
        activeThumbColor: AiPalette.accent,
        onChanged: controller.setGuide,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            guideOn
                ? 'Speaks the positioning instructions to the patient in their '
                    'app language and pauses while you talk.'
                : 'Off. The patient gets no spoken instructions or alerts.',
            style: AiText.caption,
          ),
          const SizedBox(height: AiGaps.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Alert sound', style: AiText.label),
              SegmentedButton<String>(
                showSelectedIcon: false,
                style: _Controls._segmentStyle,
                segments: const [
                  ButtonSegment<String>(value: 'beep', label: Text('Beep')),
                  ButtonSegment<String>(value: 'siren', label: Text('Siren')),
                ],
                selected: <String>{controller.guideAlert},
                onSelectionChanged:
                    guideOn ? (s) => controller.setGuideAlert(s.first) : null,
              ),
              ActionChip(
                avatar: const Icon(Icons.record_voice_over,
                    size: 16, color: AiPalette.textPrimary),
                label: const Text('Guide patient now'),
                onPressed: (aiOn && guideOn) ? controller.guideNow : null,
                labelStyle:
                    const TextStyle(color: AiPalette.textPrimary, fontSize: 12),
                backgroundColor: AiPalette.surfaceRaised,
                side: const BorderSide(color: AiPalette.border),
              ),
            ],
          ),
          if (controller.guideAlert == 'siren' && guideOn) ...[
            const SizedBox(height: 6),
            const Text(
              'Siren is loud. Use it only when the patient cannot hear the beep.',
              style: TextStyle(color: AiPalette.warning, fontSize: 11),
            ),
          ],
          if (aiOn) ...[
            const SizedBox(height: AiGaps.sm),
            _PositionStatus(
              inPosition: inPosition,
              waiting: frame == null,
              instruction: frame?.telemetry.guidanceMessage,
            ),
          ],
        ],
      ),
    );
  }
}

class _PositionStatus extends StatelessWidget {
  const _PositionStatus({
    required this.inPosition,
    required this.waiting,
    required this.instruction,
  });

  final bool inPosition;
  final bool waiting;
  final String? instruction;

  @override
  Widget build(BuildContext context) {
    final (icon, label, color) = waiting
        ? (Icons.hourglass_empty, 'Waiting for the patient\'s camera…', AiPalette.textMuted)
        : inPosition
            ? (Icons.check_circle, 'Patient in position ✓', AiPalette.success)
            : (Icons.directions_walk, 'Positioning patient…', AiPalette.warning);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AiRadii.sm),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: color, fontSize: 13, fontWeight: FontWeight.w700)),
                if (!waiting && !inPosition && instruction != null)
                  Text('Patient hears: $instruction', style: AiText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
