import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Lưu và mở file qua hộp thoại của hệ điều hành, nên không cần quyền bộ nhớ.
abstract class FileAccess {
  /// `false` nếu người dùng đóng hộp thoại.
  Future<bool> save(String name, Uint8List bytes, String mimeType);

  /// `null` nếu người dùng không chọn file nào.
  Future<Uint8List?> open();
}

class SystemFiles implements FileAccess {
  const SystemFiles();

  @override
  Future<bool> save(String name, Uint8List bytes, String mimeType) async =>
      await FilePicker.saveFile(
        fileName: name,
        bytes: bytes,
        mimeType: mimeType,
      ) !=
      null;

  @override
  Future<Uint8List?> open() async {
    final file = await FilePicker.pickFile();
    return file?.readAsBytes();
  }
}

/// Thay được trong test.
FileAccess files = const SystemFiles();

Future<bool> saveCsv(String name, String csv) =>
    files.save('$name.csv', utf8.encode(csv), 'text/csv');
