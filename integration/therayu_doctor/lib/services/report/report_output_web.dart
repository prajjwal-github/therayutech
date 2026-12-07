import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Web report output — the twin of `report_output.dart`.
///
/// The browser has no filesystem and no HTML→PDF plugin, so rather than
/// rendering a PDF ourselves we hand the report to the browser's own print
/// pipeline: the HTML goes into a hidden same-origin iframe and we call
/// `print()` on it. Choosing "Save as PDF" in that dialog produces the same
/// document the mobile builds write to Downloads.
///
/// An iframe rather than `window.open` on purpose — a popup opened after an
/// await has lost its user-gesture and gets blocked, while an iframe never
/// involves the popup blocker.

/// Not available on the web: the browser owns the rendering, so there are no
/// PDF bytes to hand back. Nothing in the app calls this on web — both entry
/// points below go straight to the print pipeline.
Future<Uint8List> renderPdf(String html, {String name = 'report'}) {
  throw UnsupportedError(
    'The browser renders reports through its own print dialog, so there are '
    'no PDF bytes to return. Use saveReport or printReport instead.',
  );
}

/// Opens the browser's print dialog for [html]; "Save as PDF" there is the web
/// equivalent of the native save-to-Downloads. Returns [filename] so callers
/// that treat a null result as "cancelled" keep working — the browser gives us
/// no way to tell whether the user completed the save.
Future<String?> saveReport(String html, String filename) async {
  await _printViaIframe(html);
  return filename;
}

/// Opens the browser's print preview for [html].
Future<void> printReport(String html) => _printViaIframe(html);

Future<void> _printViaIframe(String html) async {
  final web.HTMLIFrameElement frame =
      web.document.createElement('iframe') as web.HTMLIFrameElement;
  frame.style
    ..position = 'fixed'
    ..right = '0'
    ..bottom = '0'
    ..width = '0'
    ..height = '0'
    ..border = '0';

  final completer = Completer<void>();
  frame.onload = ((web.Event _) {
    // contentWindow is same-origin: srcdoc inherits the embedding document's
    // origin, so focus() + print() are allowed here.
    frame.contentWindow?.focus();
    frame.contentWindow?.print();
    if (!completer.isCompleted) completer.complete();
  }).toJS;

  web.document.body?.appendChild(frame);
  // srcdoc is typed as JSAny (TrustedHTML) in package:web.
  frame.srcdoc = html.toJS;

  await completer.future.timeout(
    const Duration(seconds: 20),
    onTimeout: () {},
  );

  // The print dialog is modal and synchronous in every current browser, but
  // give it a beat before tearing the frame down so a slow one still has its
  // document.
  // Closure, not a tear-off: dart2js rejects tear-offs of external
  // extension-type interop members.
  Timer(const Duration(seconds: 60), () => frame.remove());
}
