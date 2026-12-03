import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:typed_data';

/// Opens a file input for choosing an image from the library (web only).
Future<Uint8List?> pickImageBytesForWeb({required bool capture}) async {
  if (capture) return null;
  final input = html.FileUploadInputElement()..accept = 'image/*';

  final completer = Completer<Uint8List?>();
  late StreamSubscription<void> changeSub;
  late StreamSubscription<void> focusSub;

  void finish(Uint8List? data) {
    if (completer.isCompleted) return;
    completer.complete(data);
    changeSub.cancel();
    focusSub.cancel();
  }

  changeSub = input.onChange.listen((_) async {
    final files = input.files;
    if (files == null || files.isEmpty) {
      finish(null);
      return;
    }
    final reader = html.FileReader();
    reader.readAsDataUrl(files.first);
    await reader.onLoadEnd.first;
    final result = reader.result;
    if (result is! String) {
      finish(null);
      return;
    }
    final comma = result.indexOf(',');
    final b64 = comma >= 0 ? result.substring(comma + 1) : result;
    finish(base64Decode(b64));
  });

  focusSub = html.window.onFocus.listen((_) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final files = input.files;
    if (files == null || files.isEmpty) {
      finish(null);
    }
  });

  input.click();
  return completer.future;
}

/// Opens the device webcam via getUserMedia, shows a live preview,
/// and returns the captured photo bytes (web only).
Future<Uint8List?> capturePhotoFromWebCamera() async {
  final mediaDevices = html.window.navigator.mediaDevices;
  if (mediaDevices == null) {
    return await pickImageBytesForWeb(capture: true);
  }

  html.MediaStream? stream;
  try {
    stream = await mediaDevices.getUserMedia({
      'video': {'facingMode': 'environment'},
      'audio': false,
    });
  } catch (_) {
    return await pickImageBytesForWeb(capture: true);
  }

  final video = html.VideoElement()
    ..srcObject = stream
    ..autoplay = true
    ..muted = true
    ..style.cssText =
        'width:100%;height:100%;object-fit:contain;background:#000;';
  video.setAttribute('playsinline', '');

  // Wait for the stream to settle so the canvas has real dimensions.
  await video.onLoadedMetadata.first;

  final overlay = html.DivElement()
    ..style.cssText =
        'position:fixed;inset:0;z-index:2147483647;background:#000;'
        'display:flex;flex-direction:column;';

  final videoWrap = html.DivElement()
    ..style.cssText = 'flex:1;display:flex;align-items:center;'
        'justify-content:center;overflow:hidden;'
    ..append(video);

  final bar = html.DivElement()
    ..style.cssText =
        'padding:16px;display:flex;gap:12px;justify-content:center;'
        'background:#111;';

  final completer = Completer<Uint8List?>();

  void cleanup() {
    js.JsObject.fromBrowserObject(video)['srcObject'] = null;
    overlay.remove();
  }

  void finish(Uint8List? data) {
    if (completer.isCompleted) return;
    cleanup();
    completer.complete(data);
  }

  final cancelBtn = html.ButtonElement()
    ..text = 'Cancel'
    ..style.cssText =
        'flex:1;padding:14px;font-size:16px;border-radius:12px;'
        'border:none;background:#444;color:#fff;cursor:pointer;'
    ..onClick.listen((_) => finish(null));

  final captureBtn = html.ButtonElement()
    ..text = 'Capture'
    ..style.cssText =
        'flex:1;padding:14px;font-size:16px;font-weight:600;'
        'border-radius:12px;border:none;background:#2563eb;color:#fff;'
        'cursor:pointer;'
    ..onClick.listen((_) {
      final vw = video.videoWidth;
      final vh = video.videoHeight;
      if (vw == 0 || vh == 0) return;
      final canvas = html.CanvasElement(width: vw, height: vh);
      final ctx = canvas.getContext('2d') as html.CanvasRenderingContext2D;
      ctx.drawImage(video, 0, 0);
      final dataUrl = js.JsObject.fromBrowserObject(canvas)
          .callMethod('toDataURL', ['image/jpeg', 0.85]) as String;
      final comma = dataUrl.indexOf(',');
      final b64 = comma >= 0 ? dataUrl.substring(comma + 1) : dataUrl;
      finish(base64Decode(b64));
    });

  bar.append(cancelBtn);
  bar.append(captureBtn);
  overlay.append(videoWrap);
  overlay.append(bar);
  html.document.body?.append(overlay);

  try {
    await video.play();
  } catch (_) {
    // Autoplay may be blocked; user can still press Capture.
  }

  return completer.future;
}
