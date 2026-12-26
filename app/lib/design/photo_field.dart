import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../bridge/api/store.dart' as store;
import '../bridge/third_party/aio_app/model.dart';
import '../platform/images.dart';
import 'errors.dart';
import 'formats.dart';
import 'layout.dart';

/// Ảnh của một biểu mẫu. Thêm và bỏ ảnh chỉ có hiệu lực khi người dùng bấm Lưu, giống
/// các ô còn lại.
class PhotoDraft {
  /// [ownerId] rỗng khi bản ghi chưa được tạo.
  PhotoDraft(String? ownerId)
    : saved = [
        if (ownerId != null)
          ...compute(() => store.listPhotos(ownerId: ownerId)).$1 ?? const [],
      ];

  final List<PhotoFile> saved;
  final List<Uint8List> added = [];
  final List<PhotoFile> _removed = [];

  /// Gọi sau khi bản ghi đã lưu. Lỗi ảnh chỉ được báo, không ném ra, để bấm Lưu lần nữa
  /// không tạo bản ghi thứ hai.
  void commit(BuildContext context, String ownerId) {
    attempt(context, () {
      for (final p in _removed) {
        store.deletePhoto(id: p.id);
      }
      for (final jpeg in added) {
        store.addPhoto(ownerId: ownerId, jpeg: jpeg);
      }
    });
  }
}

class PhotoField extends StatefulWidget {
  const PhotoField({super.key, required this.draft});

  final PhotoDraft draft;

  @override
  State<PhotoField> createState() => _PhotoFieldState();
}

class _PhotoFieldState extends State<PhotoField> {
  /// Đủ để đọc hóa đơn, mỗi ảnh khoảng vài trăm KB.
  static const _longestSide = 1600;

  bool _busy = false;

  Future<void> _add({required bool camera}) async {
    setState(() => _busy = true);
    try {
      final photo = await images.pick(camera: camera);
      if (photo != null) {
        widget.draft.added.add(
          await images.encode(photo, longestSide: _longestSide),
        );
      }
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'photos'),
      );
      if (mounted) showMessage(context, context.l10n.photoFailed);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.photos, style: Theme.of(context).textTheme.titleSmall),
        if (draft.saved.isNotEmpty || draft.added.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in draft.saved)
                _thumbnail(FileImage(File(p.path)), () {
                  draft.saved.remove(p);
                  draft._removed.add(p);
                }),
              for (final bytes in draft.added)
                _thumbnail(MemoryImage(bytes), () => draft.added.remove(bytes)),
            ],
          ),
        if (_busy) const LinearProgressIndicator(),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('photo-camera'),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l10n.photoAdd),
              onPressed: _busy ? null : () => _add(camera: true),
            ),
            OutlinedButton.icon(
              key: const ValueKey('photo-gallery'),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.photoPick),
              onPressed: _busy ? null : () => _add(camera: false),
            ),
          ],
        ),
        if (draft.added.isNotEmpty)
          Text(l10n.photoUnsaved, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _thumbnail(ImageProvider image, VoidCallback remove) => Column(
    children: [
      PhotoThumbnail(image: image),
      IconButton(
        icon: const Icon(Icons.close),
        tooltip: context.l10n.photoRemove,
        onPressed: () => setState(remove),
      ),
    ],
  );
}

/// Ảnh nhỏ; chạm để xem lớn.
class PhotoThumbnail extends StatelessWidget {
  const PhotoThumbnail({super.key, required this.image});

  static const _side = 96.0;

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    image: true,
    label: context.l10n.photoView,
    child: InkWell(
      onTap: () => openPage(context, _PhotoPage(image: image)),
      child: Image(
        image: ResizeImage(image, width: 300, policy: ResizeImagePolicy.fit),
        width: _side,
        height: _side,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.square(
          dimension: _side,
          child: Icon(Icons.broken_image_outlined),
        ),
      ),
    ),
  );
}

class _PhotoPage extends StatelessWidget {
  const _PhotoPage({required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
    ),
    body: InteractiveViewer(
      maxScale: 8,
      child: Center(child: Image(image: image)),
    ),
  );
}
