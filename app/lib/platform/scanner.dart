import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Chụp ảnh và đọc chữ ngay trên máy. Ảnh bị xóa sau khi đọc xong.
abstract class TextScanner {
  /// Các dòng chữ đọc được, hoặc `null` nếu người dùng không chọn ảnh.
  Future<List<String>?> scan({bool camera = true});
}

class CameraTextScanner implements TextScanner {
  const CameraTextScanner();

  @override
  Future<List<String>?> scan({bool camera = true}) async {
    final photo = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 2400,
    );
    if (photo == null) return null;
    try {
      return await readLines(photo.path);
    } finally {
      await File(photo.path).delete().catchError((_) => File(photo.path));
    }
  }
}

Future<List<String>> readLines(String path) async {
  final recognizer = TextRecognizer();
  try {
    final text = await recognizer.processImage(InputImage.fromFilePath(path));
    return [
      for (final block in text.blocks)
        for (final line in block.lines) line.text,
    ];
  } finally {
    await recognizer.close();
  }
}

/// Thay được trong test.
TextScanner textScanner = const CameraTextScanner();
