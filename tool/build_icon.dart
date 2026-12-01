// One-off: derives the launcher artwork from the client's supplied logo.
//
//   dart run tool/build_icon.dart ../Hellofit-Trainer.png
//
// Writes `assets/images/app_icon.png` — the source squared up to 1024, which
// is the size iOS wants and the source (514) is not. The ground is left as the
// artwork's own charcoal, so the same file serves as the adaptive foreground:
// flutter_launcher_icons insets it 16% into a background of that same colour,
// and the seam is invisible because the two are one value.
import 'dart:io';
import 'package:image/image.dart' as img;

const int canvas = 1024;

void main(List<String> args) {
  final src = img.decodePng(File(args[0]).readAsBytesSync())!;
  final c = src.getPixel(0, 0);
  String hex(num v) => v.toInt().toRadixString(16).padLeft(2, '0');
  stdout.writeln('source ${src.width}x${src.height} '
      'ground #${hex(c.r)}${hex(c.g)}${hex(c.b)} alpha ${c.a.toInt()}');

  final square = img.copyResize(src,
      width: canvas, height: canvas, interpolation: img.Interpolation.cubic);
  File('assets/images/app_icon.png').writeAsBytesSync(img.encodePng(square));
  stdout.writeln('wrote assets/images/app_icon.png (${canvas}px)');
}
