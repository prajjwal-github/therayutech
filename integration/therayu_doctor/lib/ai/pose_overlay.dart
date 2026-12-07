import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'pose_frame.dart';
import 'pose_interpolator.dart';
import 'skeleton_painter.dart';

/// ============================================================================
/// POSE OVERLAY
/// ============================================================================
/// Draws the skeleton and joint angles on top of an `RTCVideoView`.
///
/// The video view scales the camera picture to fill (cover) or fit (contain)
/// its box, so the overlay works out the exact rectangle the picture lands in
/// and paints inside that rectangle only. That is what keeps the bones on the
/// body instead of drifting when the view's shape differs from the camera's.
///
/// It repaints at display rate only while the skeleton is gliding towards a new
/// position, then stops ticking, so an idle overlay costs nothing.
/// ============================================================================
class PoseOverlay extends StatefulWidget {
  const PoseOverlay({
    super.key,
    required this.frame,
    required this.interpolator,
    this.cover = true,
    this.mirrorX = false,
    this.showArcs = true,
    this.showBadge = false,
    this.showHands = false,
  });

  final PoseFrame? frame;
  final PoseInterpolator interpolator;

  /// Must match the `objectFit` of the video view underneath: true for
  /// RTCVideoViewObjectFitCover, false for RTCVideoViewObjectFitContain.
  final bool cover;

  /// True when the video view underneath is mirrored (the self-view).
  final bool mirrorX;
  final bool showArcs;
  final bool showBadge;
  final bool showHands;

  @override
  State<PoseOverlay> createState() => _PoseOverlayState();
}

class _PoseOverlayState extends State<PoseOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final _repaint = _Tick();
  DateTime _lastPush = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    widget.interpolator.addListener(_onPush);
  }

  @override
  void didUpdateWidget(PoseOverlay old) {
    super.didUpdateWidget(old);
    if (old.interpolator != widget.interpolator) {
      old.interpolator.removeListener(_onPush);
      widget.interpolator.addListener(_onPush);
    }
  }

  void _onPush() {
    _lastPush = DateTime.now();
    if (!_ticker.isActive) _ticker.start();
  }

  void _onTick(Duration _) {
    _repaint.fire();
    // The glide lasts at most ~70 ms; keep ticking a little longer, then rest
    // until the next result arrives.
    if (DateTime.now().difference(_lastPush).inMilliseconds > 150) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    widget.interpolator.removeListener(_onPush);
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = widget.frame;
    if (frame == null || !frame.hasSkeleton) return const SizedBox.expand();

    return IgnorePointer(
      child: LayoutBuilder(builder: (context, box) {
        final view = Size(box.maxWidth, box.maxHeight);
        final rect = videoRect(view, frame.frameAspect, cover: widget.cover);
        return ClipRect(
          child: Stack(children: [
            Positioned.fromRect(
              rect: rect,
              child: CustomPaint(
                painter: SkeletonPainter(
                  frame: frame,
                  mode: frame.bodyMode,
                  showBones: true,
                  showJoints: true,
                  showHands: widget.showHands,
                  showArcs: widget.showArcs,
                  showBadge: widget.showBadge,
                  interpolator: widget.interpolator,
                  repaint: _repaint,
                  mirrorX: widget.mirrorX,
                ),
              ),
            ),
          ]),
        );
      }),
    );
  }
}

/// The rectangle, in view coordinates, that a picture of [aspect] (width /
/// height) occupies when scaled into [view] with cover or contain fit.
Rect videoRect(Size view, double? aspect, {required bool cover}) {
  if (aspect == null || aspect <= 0 || view.isEmpty) return Offset.zero & view;
  final viewAspect = view.width / view.height;
  final widthBound = cover ? aspect < viewAspect : aspect > viewAspect;
  final size = widthBound
      ? Size(view.width, view.width / aspect)
      : Size(view.height * aspect, view.height);
  return Rect.fromCenter(
    center: view.center(Offset.zero),
    width: size.width,
    height: size.height,
  );
}

class _Tick extends ChangeNotifier {
  void fire() => notifyListeners();
}
