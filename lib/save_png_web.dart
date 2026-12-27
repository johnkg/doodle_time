import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Web: triggers a normal browser download of the PNG.
Future<bool> savePng(Uint8List bytes, String fileName) async {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'image/png'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = fileName;
  anchor.click();
  web.URL.revokeObjectURL(url);
  return true;
}

Future<bool> sharePng(Uint8List bytes, String name) async {
  final file =
      web.File([bytes.toJS].toJS, name, web.FilePropertyBag(type: 'image/png'));
  final data = web.ShareData(files: [file].toJS, title: 'Doodle Time');
  try {
    if (web.window.navigator.canShare(data)) {
      try {
        await web.window.navigator.share(data).toDart;
        return true;
      } catch (_) {
        return false;
      }
    }
  } catch (_) {/* Older browsers lack file sharing. */}
  return savePng(bytes, name);
}
