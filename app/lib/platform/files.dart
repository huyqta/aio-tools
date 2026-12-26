import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class PickedFile {
  const PickedFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Lưu và mở file qua hộp thoại của hệ điều hành, nên không cần quyền bộ nhớ.
abstract class FileAccess {
  /// `false` nếu người dùng đóng hộp thoại.
  Future<bool> save(String name, Uint8List bytes, String mimeType);

  /// `null` nếu người dùng không chọn file nào.
  Future<Uint8List?> open();

  /// [extensions] rỗng là mọi loại file. Danh sách rỗng nếu người dùng không chọn.
  Future<List<PickedFile>> pick(List<String> extensions, {bool multiple});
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

  @override
  Future<List<PickedFile>> pick(
    List<String> extensions, {
    bool multiple = false,
  }) async {
    final type = extensions.isEmpty ? FileType.any : FileType.custom;
    final allowed = extensions.isEmpty ? null : extensions;
    final chosen = multiple
        ? await FilePicker.pickFiles(type: type, allowedExtensions: allowed)
        : [?await FilePicker.pickFile(type: type, allowedExtensions: allowed)];
    return [for (final f in chosen) PickedFile(f.name, await f.readAsBytes())];
  }
}

/// Thay được trong test.
FileAccess files = const SystemFiles();

Future<bool> saveCsv(String name, String csv) =>
    files.save('$name.csv', utf8.encode(csv), 'text/csv');
