// ignore_for_file: depend_on_referenced_packages, avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  File? sourceFile;
  for (final path in [
    'assets/ledgerly_logo.png',
    'assets/icon/ledgerly_icon.png',
    'assets/Ledgerly_Invoice_Pro_App_png.png',
  ]) {
    if (File(path).existsSync()) {
      sourceFile = File(path);
      break;
    }
  }

  if (sourceFile == null) {
    final dir = Directory('assets');
    for (final entity in dir.listSync()) {
      if (entity is File && entity.path.endsWith('.png')) {
        sourceFile = entity;
        break;
      }
    }
  }

  if (sourceFile == null || !sourceFile.existsSync()) {
    print('Error: No source logo found in assets/');
    return;
  }

  print('Processing official logo from ${sourceFile.path}');
  final bytes = sourceFile.readAsBytesSync();
  final original = img.decodeImage(bytes);
  if (original == null) {
    print('Error: Could not decode logo image');
    return;
  }

  Directory('assets/windows').createSync(recursive: true);
  Directory('windows/runner/resources').createSync(recursive: true);

  void saveResized(int width, int height, String path) {
    final resized = img.copyResize(original, width: width, height: height);
    File(path).writeAsBytesSync(img.encodePng(resized));
    print('Saved: $path (${width}x$height)');
  }

  saveResized(512, 512, 'assets/ledgerly_logo.png');
  saveResized(512, 512, 'assets/icon/ledgerly_icon.png');
  saveResized(150, 150, 'assets/windows/StoreLogo.png');
  saveResized(150, 150, 'assets/windows/Square150x150Logo.png');
  saveResized(71, 71, 'assets/windows/Square71x71Logo.png');
  saveResized(44, 44, 'assets/windows/Square44x44Logo.png');

  final icoImage = img.copyResize(original, width: 256, height: 256);
  File('windows/runner/resources/app_icon.ico').writeAsBytesSync(img.encodePng(icoImage));
  print('Saved: windows/runner/resources/app_icon.ico');

  print('All Windows folder assets and icons successfully synchronized with the official logo!');
}
