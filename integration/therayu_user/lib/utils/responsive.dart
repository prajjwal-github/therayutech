import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Universal responsiveness for the web builds.
///
/// Both apps are phone-first, but their Flutter-web builds land on a viewport
/// that can be anything: a 320-px budget phone browser, a 360-px phone whose
/// URL bar has eaten 140 px of height, a tablet, or a 2560-px desktop window.
/// Everything in here reacts to the *viewport*, never to a hardcoded design
/// size, so a screen written once fits all of them.
///
/// Three things fix the vast majority of "the screen isn't fully visible"
/// reports, in order of impact:
///
/// 1. [ViewportScrollView] instead of a `SingleChildScrollView` wrapping a
///    `Container(height: MediaQuery.size.height)`. That old pattern pins the
///    content to exactly one viewport, so as soon as the viewport is shorter
///    than the design — which is every mobile browser — the bottom of the page
///    is clipped *and* unreachable, because the scroll view has nothing left
///    to scroll.
/// 2. [ResponsiveShell] on `MaterialApp.builder`, which clamps the browser's
///    font scale, scales the whole UI down on viewports narrower than the
///    design width, and centres the phone-shaped UI on desktop instead of
///    stretching it.
/// 3. The [ResponsiveContext] helpers, so new screens pick sizes off the
///    viewport rather than off a magic number.
class Breakpoints {
  const Breakpoints._();

  /// The width the existing screens were drawn against. Narrower viewports are
  /// scaled down by [ResponsiveShell] rather than left to overflow.
  static const double designWidth = 360;

  /// Below this the viewport is a phone. Between this and [medium] it is a
  /// large phone or a small tablet; above it, a tablet or desktop browser.
  static const double compact = 600;
  static const double medium = 1024;

  /// Phone-first UI is capped at this width on wide viewports and centred,
  /// rather than smeared across a desktop window. Raise it (or pass
  /// [double.infinity] to [ResponsiveShell]) to let the UI use the full window.
  static const double maxContentWidth = 640;

  /// Viewports shorter than this are "short": a mobile browser showing its URL
  /// bar, or a phone held in landscape. Screens should trade decorative
  /// vertical space for content at this height instead of overflowing.
  static const double shortHeight = 640;

  /// The browser/OS font-size setting is honoured, but only this far — beyond
  /// it, rows of fixed-height chips and buttons start to tear.
  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.30;
}

/// Coarse size class of the current viewport.
enum ScreenClass {
  /// Phone-width viewport (< [Breakpoints.compact]).
  compact,

  /// Large phone / small tablet (< [Breakpoints.medium]).
  medium,

  /// Tablet or desktop browser.
  expanded,
}

extension ResponsiveContext on BuildContext {
  /// Size of the viewport this widget is laid out in. Inside [ResponsiveShell]
  /// this is already the *content* size, not the raw window size.
  Size get viewport => MediaQuery.sizeOf(this);

  double get viewportWidth => viewport.width;

  double get viewportHeight => viewport.height;

  ScreenClass get screenClass {
    final double width = viewportWidth;
    if (width >= Breakpoints.medium) return ScreenClass.expanded;
    if (width >= Breakpoints.compact) return ScreenClass.medium;
    return ScreenClass.compact;
  }

  bool get isCompact => screenClass == ScreenClass.compact;

  bool get isTablet => screenClass == ScreenClass.medium;

  bool get isDesktop => screenClass == ScreenClass.expanded;

  /// True on the viewports that clip fixed-height page designs: a mobile
  /// browser with its chrome showing, or a phone in landscape.
  bool get isShortViewport => viewportHeight < Breakpoints.shortHeight;

  bool get isLandscape => viewportWidth > viewportHeight;

  /// Picks a value per size class, falling back to the next smaller one.
  T adaptive<T>({required T compact, T? medium, T? expanded}) {
    switch (screenClass) {
      case ScreenClass.expanded:
        return expanded ?? medium ?? compact;
      case ScreenClass.medium:
        return medium ?? compact;
      case ScreenClass.compact:
        return compact;
    }
  }

  /// Horizontal page margin that grows with the viewport.
  double get gutter => adaptive(compact: 16.0, medium: 24.0, expanded: 32.0);

  EdgeInsets get pagePadding => EdgeInsets.symmetric(horizontal: gutter);

  /// Scales a dimension authored against [Breakpoints.designWidth] to the
  /// current viewport, clamped so nothing turns comical on a desktop window.
  double scaled(double value, {double min = 0.85, double max = 1.25}) {
    final double factor =
        (viewportWidth / Breakpoints.designWidth).clamp(min, max);
    return value * factor;
  }

  /// Vertical spacing that collapses on short viewports, where the gaps between
  /// elements are what push the last button off screen.
  double spacing(double value, {double shortFactor = 0.6}) =>
      isShortViewport ? value * shortFactor : value;

  /// How many tiles of at least [minTileWidth] fit across the content area.
  int gridColumns({
    double minTileWidth = 160,
    int max = 4,
    double spacing = 12,
  }) {
    final double usable = viewportWidth - (gutter * 2);
    final int fit = ((usable + spacing) / (minTileWidth + spacing)).floor();
    return fit.clamp(1, max);
  }
}

/// Wraps the app's navigator (via `MaterialApp.builder`) and makes every screen
/// underneath survive any viewport.
///
/// * Clamps the text scale to [Breakpoints.minTextScale] ..
///   [Breakpoints.maxTextScale], so a browser or OS font setting cannot tear
///   fixed-height rows apart.
/// * On viewports narrower than [Breakpoints.designWidth] (320-px phones, the
///   Galaxy Fold cover screen) it lays the UI out at the design width and
///   scales it down to fit, instead of letting every fixed-width row overflow.
/// * On viewports wider than [Breakpoints.compact] it centres the phone-shaped
///   UI at [maxContentWidth] over [backdrop], instead of stretching a
///   one-column layout across a desktop window.
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({
    super.key,
    required this.child,
    this.backdrop = const Color(0xFF0A3547),
    this.maxContentWidth = Breakpoints.maxContentWidth,
  });

  final Widget child;

  /// Painted either side of the centred content on wide viewports.
  final Color backdrop;

  /// Width the content is capped at on wide viewports. [double.infinity]
  /// disables the capping and lets the UI fill the window.
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final MediaQueryData clamped = media.copyWith(
      textScaler: media.textScaler.clamp(
        minScaleFactor: Breakpoints.minTextScale,
        maxScaleFactor: Breakpoints.maxTextScale,
      ),
    );

    return MediaQuery(
      data: clamped,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;
          if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
            return child;
          }
          if (width > maxContentWidth && width >= Breakpoints.compact) {
            return _centred(clamped, width, height);
          }
          if (width < Breakpoints.designWidth) {
            return _scaledDown(clamped, width, height);
          }
          return child;
        },
      ),
    );
  }

  /// Desktop / tablet: a centred phone-width column on a solid backdrop.
  Widget _centred(MediaQueryData media, double width, double height) {
    final double contentWidth = math.min(width, maxContentWidth);
    return ColoredBox(
      color: backdrop,
      child: Center(
        child: SizedBox(
          width: contentWidth,
          height: height,
          child: MediaQuery(
            data: media.copyWith(size: Size(contentWidth, height)),
            child: child,
          ),
        ),
      ),
    );
  }

  /// Very narrow phones: lay out at the design width, then scale the finished
  /// UI down uniformly so nothing overflows horizontally. Hit-testing follows
  /// the transform, so taps still land where they look like they should.
  Widget _scaledDown(MediaQueryData media, double width, double height) {
    final double scale = width / Breakpoints.designWidth;
    final double logicalHeight = height / scale;
    return FittedBox(
      fit: BoxFit.fill,
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: Breakpoints.designWidth,
        height: logicalHeight,
        child: MediaQuery(
          data: media.copyWith(
            size: Size(Breakpoints.designWidth, logicalHeight),
            padding: media.padding / scale,
            viewPadding: media.viewPadding / scale,
            viewInsets: media.viewInsets / scale,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A scroll view whose child gets *at least* one viewport of height and starts
/// scrolling the moment it needs more.
///
/// This is the drop-in replacement for
/// `SingleChildScrollView(child: Container(height: MediaQuery.size.height, …))`.
/// That pattern looks right on the phone it was designed on and clips its own
/// bottom everywhere else: the child is pinned to exactly the viewport height,
/// so the scroll view never has anything to scroll and the overflowing content
/// is simply unreachable.
///
/// Set [intrinsic] when the child is a [Column] containing [Expanded] or
/// [Spacer] children that must keep working once the content outgrows the
/// viewport.
class ViewportScrollView extends StatelessWidget {
  const ViewportScrollView({
    super.key,
    required this.child,
    this.padding,
    this.physics,
    this.intrinsic = false,
    this.controller,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool intrinsic;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double vertical =
            padding?.resolve(Directionality.of(context)).vertical ?? 0;
        final double minHeight = constraints.maxHeight.isFinite
            ? math.max(0.0, constraints.maxHeight - vertical)
            : 0.0;
        Widget content = child;
        if (intrinsic) content = IntrinsicHeight(child: content);
        return SingleChildScrollView(
          controller: controller,
          padding: padding,
          physics: physics ?? const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: content,
          ),
        );
      },
    );
  }
}

/// Caps a subtree at a readable width and centres it. Useful inside a page that
/// [ResponsiveShell] is deliberately not capping.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
