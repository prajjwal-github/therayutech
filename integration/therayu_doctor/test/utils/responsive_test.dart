import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/utils/responsive.dart';

/// Regression cover for the web-layout rules in `lib/utils/responsive.dart`.
/// The bug these guard against: a page pinned to `MediaQuery.size.height`
/// renders fine on the phone it was designed on and clips its own bottom on
/// every viewport that is shorter -- which, on the web build, is every mobile
/// browser showing its URL bar.
void main() {
  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  group('ViewportScrollView', () {
    testWidgets('stretches short content to fill the viewport', (tester) async {
      await setViewport(tester, const Size(360, 800));
      const fillKey = Key('fill');

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ViewportScrollView(
              intrinsic: true,
              child: Column(
                children: [
                  SizedBox(height: 100),
                  Expanded(child: SizedBox(key: fillKey)),
                ],
              ),
            ),
          ),
        ),
      );

      // The Expanded takes the leftover viewport, so a page background reaches
      // the bottom of the screen instead of stopping where the content ends.
      expect(tester.getSize(find.byKey(fillKey)).height, 700);
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrolls, without overflowing, when the content is taller than '
        'the viewport', (tester) async {
      await setViewport(tester, const Size(360, 500));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ViewportScrollView(
              intrinsic: true,
              child: Column(
                children: [
                  SizedBox(height: 400),
                  Expanded(child: SizedBox()),
                  SizedBox(height: 400, child: Text('bottom')),
                ],
              ),
            ),
          ),
        ),
      );

      // No RenderFlex overflow...
      expect(tester.takeException(), isNull);
      // ...and the part past the fold is actually reachable. The old
      // `Container(height: size.height)` left maxScrollExtent at 0, so it was
      // clipped with no way to scroll to it.
      final ScrollPosition position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      expect(position.maxScrollExtent, greaterThan(0));

      await tester.drag(find.byType(Scrollable), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('bottom')).dy, lessThan(500));
    });
  });

  group('ResponsiveShell', () {
    testWidgets('clamps an extreme browser font scale', (tester) async {
      await setViewport(tester, const Size(360, 640));
      late TextScaler seen;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(3),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ResponsiveShell(
              child: Builder(
                builder: (BuildContext context) {
                  seen = MediaQuery.textScalerOf(context);
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      );

      expect(seen.scale(10), closeTo(10 * Breakpoints.maxTextScale, 0.001));
    });

    testWidgets('caps the content width on a desktop viewport', (tester) async {
      await setViewport(tester, const Size(1440, 900));
      const pageKey = Key('page');

      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) =>
              ResponsiveShell(child: child!),
          home: const SizedBox.expand(key: pageKey),
        ),
      );

      // Phone-shaped UI stays phone-shaped and centred instead of being
      // stretched across the window.
      expect(
        tester.getSize(find.byKey(pageKey)).width,
        Breakpoints.maxContentWidth,
      );
      expect(tester.getSize(find.byKey(pageKey)).height, 900);
    });

    testWidgets('lays a sub-360-px viewport out at the design width and scales '
        'it down', (tester) async {
      await setViewport(tester, const Size(320, 640));
      const pageKey = Key('page');

      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) =>
              ResponsiveShell(child: child!),
          home: const SizedBox.expand(key: pageKey),
        ),
      );

      // Laid out at 360 -- so a row of fixed-width chips that fits a 360-px
      // phone still fits here...
      expect(
        tester.getSize(find.byKey(pageKey)).width,
        Breakpoints.designWidth,
      );
      // ...but painted into the 320 px the browser actually gives us.
      expect(tester.getRect(find.byKey(pageKey)).width, moreOrLessEquals(320));
    });

    testWidgets('leaves a normal phone viewport untouched', (tester) async {
      await setViewport(tester, const Size(390, 844));
      const pageKey = Key('page');

      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) =>
              ResponsiveShell(child: child!),
          home: const SizedBox.expand(key: pageKey),
        ),
      );

      expect(tester.getSize(find.byKey(pageKey)), const Size(390, 844));
      expect(tester.getRect(find.byKey(pageKey)).width, moreOrLessEquals(390));
    });
  });
}
