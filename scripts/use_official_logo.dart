// ignore_for_file: depend_on_referenced_packages, avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final sourceFile = File('assets/ledgerly_logo.png').existsSync()
      ? File('assets/ledgerly_logo.png')
      : File('assets/icon/ledgerly_icon.png');

  if (!sourceFile.existsSync()) {
    print('Error: Source logo not found in assets/');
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

  void saveTile(int size, String path) {
    final resized = img.copyResize(original, width: size, height: size);
    File(path).writeAsBytesSync(img.encodePng(resized));
    print('Saved tile: $path (${size}x$size)');
  }

  saveTile(150, 'assets/windows/StoreLogo.png');
  saveTile(150, 'assets/windows/Square150x150Logo.png');
  saveTile(71, 'assets/windows/Square71x71Logo.png');
  saveTile(44, 'assets/windows/Square44x44Logo.png');

  final icoImage = img.copyResize(original, width: 256, height: 256);
  File('windows/runner/resources/app_icon.ico').writeAsBytesSync(img.encodePng(icoImage));
  print('Saved: windows/runner/resources/app_icon.ico');

  print('All Windows folder assets updated successfully to match the official logo!');
}
