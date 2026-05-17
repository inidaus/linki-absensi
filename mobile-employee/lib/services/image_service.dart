import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

class ImageService {
  Future<File> compress(File source) async {
    final dir = await getTemporaryDirectory();
    final target = '${dir.path}/attendance_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final result = await FlutterImageCompress.compressAndGetFile(
      source.absolute.path,
      target,
      quality: 72,
      minWidth: 900,
      minHeight: 900,
      format: CompressFormat.jpeg,
    );
    if (result == null) throw StateError('Gagal kompres gambar.');
    return File(result.path);
  }
}
