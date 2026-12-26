import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

enum ImageKind {
  jpeg('jpg', 'image/jpeg'),
  webp('webp', 'image/webp'),
  png('png', 'image/png');

  const ImageKind(this.extension, this.mimeType);

  final String extension;
  final String mimeType;
}

/// Chụp, chọn và mã hóa lại ảnh bằng bộ giải mã của hệ điều hành.
abstract class ImageTools {
  /// `null` nếu người dùng không chọn. Không cần quyền đọc thư viện ảnh.
  Future<Uint8List?> pick({required bool camera});

  Future<List<Uint8List>> pickMany();

  Future<(int, int)> size(Uint8List image);

  /// Mã hóa lại, thu nhỏ nếu cạnh dài nhất vượt [longestSide]. Ảnh kết quả đã xoay đúng
  /// chiều và không còn vị trí chụp hay thông tin máy ảnh.
  Future<Uint8List> encode(
    Uint8List image, {
    int? longestSide,
    ImageKind kind,
    int quality,
  });
}

class SystemImages implements ImageTools {
  const SystemImages();

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    final photo = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
    );
    return photo == null ? null : _take(photo);
  }

  @override
  Future<List<Uint8List>> pickMany() async => [
    for (final photo in await ImagePicker().pickMultiImage())
      await _take(photo),
  ];

  Future<Uint8List> _take(XFile photo) async {
    try {
      return await photo.readAsBytes();
    } finally {
      // Đây là bản sao trong bộ nhớ đệm của ứng dụng, không phải ảnh gốc trong thư viện.
      await File(photo.path).delete().catchError((_) => File(photo.path));
    }
  }

  @override
  Future<(int, int)> size(Uint8List image) async {
    final codec = await ui.instantiateImageCodec(image);
    final frame = await codec.getNextFrame();
    final result = (frame.image.width, frame.image.height);
    frame.image.dispose();
    codec.dispose();
    return result;
  }

  @override
  Future<Uint8List> encode(
    Uint8List image, {
    int? longestSide,
    ImageKind kind = ImageKind.jpeg,
    int quality = 80,
  }) async {
    final (width, height) = await size(image);
    final longest = max(width, height);
    final ratio = longestSide == null ? 1.0 : max(1.0, longest / longestSide);
    // Giảm theo lũy thừa của 2 ngay khi giải mã: tốn ít bộ nhớ và nét hơn.
    var sample = 1;
    while (sample * 2 <= ratio) {
      sample *= 2;
    }
    return FlutterImageCompress.compressWithList(
      image,
      minWidth: max(1, (width / ratio).round()),
      minHeight: max(1, (height / ratio).round()),
      inSampleSize: sample,
      quality: quality,
      format: switch (kind) {
        ImageKind.jpeg => CompressFormat.jpeg,
        ImageKind.webp => CompressFormat.webp,
        ImageKind.png => CompressFormat.png,
      },
    );
  }
}

/// Thay được trong test.
ImageTools images = const SystemImages();
