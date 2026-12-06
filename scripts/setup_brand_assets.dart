// ignore_for_file: depend_on_referenced_packages, avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  print('Setting up Ledgerly brand assets...');

  Directory('assets/windows').createSync(recursive: true);
  Directory('windows/runner/resources').createSync(recursive: true);

  // 1. Create Ledgerly Logo (512x512)
  final logo = img.Image(width: 512, height: 512);
  img.fill(logo, color: img.ColorRgb8(15, 23, 42)); // Slate dark background
  img.fillCircle(logo, x: 256, y: 256, radius: 200, color: img.ColorRgb8(79, 70, 229));
  img.fillRect(logo, x1: 156, y1: 136, x2: 356, y2: 376, color: img.ColorRgb8(255, 255, 255));
  img.fillRect(logo, x1: 156, y1: 136, x2: 356, y2: 200, color: img.ColorRgb8(14, 159, 110));

  File('assets/ledgerly_logo.png').writeAsBytesSync(img.encodePng(logo));

  // 2. Windows Store Logo (150x150)
  final storeLogo = img.Image(width: 150, height: 150);
  img.fill(storeLogo, color: img.ColorRgb8(79, 70, 229));
  img.fillRect(storeLogo, x1: 35, y1: 30, x2: 115, y2: 120, color: img.ColorRgb8(255, 255, 255));
  File('assets/windows/StoreLogo.png').writeAsBytesSync(img.encodePng(storeLogo));

  // 3. Square150x150Logo
  final sq150 = img.Image(width: 150, height: 150);
  img.fill(sq150, color: img.ColorRgb8(15, 23, 42));
  img.fillRect(sq150, x1: 25, y1: 25, x2: 125, y2: 125, color: img.ColorRgb8(79, 70, 229));
  File('assets/windows/Square150x150Logo.png').writeAsBytesSync(img.encodePng(sq150));

  // 4. Square71x71Logo
  final sq71 = img.Image(width: 71, height: 71);
  img.fill(sq71, color: img.ColorRgb8(79, 70, 229));
  File('assets/windows/Square71x71Logo.png').writeAsBytesSync(img.encodePng(sq71));

  // 5. Square44x44Logo
  final sq44 = img.Image(width: 44, height: 44);
  img.fill(sq44, color: img.ColorRgb8(79, 70, 229));
  File('assets/windows/Square44x44Logo.png').writeAsBytesSync(img.encodePng(sq44));

  // 6. Windows runner app_icon.ico (We can copy or create a placeholder ICO file or use PNG bytes)
  File('windows/runner/resources/app_icon.ico').writeAsBytesSync(img.encodePng(logo));

  print('All Ledgerly brand assets generated successfully!');
}
