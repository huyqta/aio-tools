import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../bridge/api/store.dart' as store;
import '../bridge/third_party/aio_app/model.dart';
import 'errors.dart';
import 'fields.dart';
import 'formats.dart';

/// Khung của một công cụ: tiêu đề, nút yêu thích, và ghi nhận lần dùng gần nhất.
class ToolScaffold extends StatefulWidget {
  const ToolScaffold({
    super.key,
    required this.toolId,
    required this.title,
    required this.children,
    this.actions = const [],
    this.floatingActionButton,
  });

  final String toolId;
  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? floatingActionButton;

  @override
  State<ToolScaffold> createState() => _ToolScaffoldState();
}

class _ToolScaffoldState extends State<ToolScaffold> {
  late final bool _favorite = recordUse(widget.toolId);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      actions: [
        ...widget.actions,
        FavoriteButton(toolId: widget.toolId, initial: _favorite),
      ],
    ),
    floatingActionButton: widget.floatingActionButton,
    body: SafeArea(
      child: ListView(
        // Chừa chỗ để nút nổi không che dòng cuối.
        padding: EdgeInsets.only(
          top: 16,
          bottom: widget.floatingActionButton == null ? 24 : 96,
        ),
        children: widget.children,
      ),
    ),
  );
}

/// Ghi nhận lần dùng này cho mục "Gần đây"; trả về công cụ có được yêu thích không.
bool recordUse(String toolId) {
  try {
    store.touchTool(id: toolId);
    return store.favoriteTools().contains(toolId);
  } on AppError {
    // Không lưu được lịch sử thì công cụ vẫn phải dùng được.
    return false;
  }
}

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.toolId,
    required this.initial,
  });

  final String toolId;
  final bool initial;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late bool _favorite = widget.initial;

  void _toggle() {
    final next = !_favorite;
    if (attempt(
      context,
      () => store.setFavorite(id: widget.toolId, favorite: next),
    )) {
      setState(() => _favorite = next);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    key: const ValueKey('favorite'),
    icon: Icon(_favorite ? Icons.star : Icons.star_border),
    tooltip: _favorite ? context.l10n.favoriteRemove : context.l10n.favoriteAdd,
    onPressed: _toggle,
  );
}

/// Khung biểu mẫu thêm hoặc sửa. [onSave] ném `AppError` thì lỗi hiện đúng ô.
class EditScaffold extends StatelessWidget {
  const EditScaffold({
    super.key,
    required this.title,
    required this.onSave,
    required this.onError,
    required this.children,
    this.onDelete,
    this.deleteBody,
  });

  final String title;
  final VoidCallback onSave;
  final ValueChanged<AppError> onError;
  final VoidCallback? onDelete;
  final String? deleteBody;
  final List<Widget> children;

  void _save(BuildContext context) {
    try {
      onSave();
      Navigator.pop(context, true);
    } on AppError catch (e) {
      onError(e);
      // Ô lỗi có thể đang nằm ngoài màn hình, nên luôn báo thêm ở dưới.
      showMessage(context, errorText(context.l10n, e.code));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = context.l10n;
    final sure = await confirm(
      context,
      title: l10n.deleteTitle,
      body: deleteBody ?? l10n.deleteBody,
      action: l10n.delete,
    );
    if (sure && context.mounted && attempt(context, onDelete!)) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        if (onDelete != null)
          IconButton(
            key: const ValueKey('delete'),
            icon: const Icon(Icons.delete_outline),
            tooltip: context.l10n.delete,
            onPressed: () => _delete(context),
          ),
      ],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          FormColumn(children: children),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              key: const ValueKey('save'),
              onPressed: () => _save(context),
              child: Text(context.l10n.save),
            ),
          ),
        ],
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

class NoteText extends StatelessWidget {
  const NoteText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

/// Khi danh sách chưa có gì: nói rõ chỗ này để làm gì.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      spacing: 16,
      children: [
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
        Text(text, textAlign: TextAlign.center),
      ],
    ),
  );
}

/// Kết quả chính của một công cụ, kèm nút sao chép.
class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.value,
    this.label,
    this.details = const [],
  });

  final String? label;

  /// `null` khi chưa đủ dữ liệu để tính.
  final String? value;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final value = this.value;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      color: colors.primaryContainer,
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.onPrimaryContainer),
        child: value == null
            ? Text(l10n.resultHint)
            : Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          if (label != null) Text(label!),
                          Text(
                            value,
                            key: const ValueKey('result'),
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(color: colors.onPrimaryContainer),
                          ),
                          for (final line in details) Text(line),
                        ],
                      ),
                    ),
                  ),
                  CopyButton(value, color: colors.onPrimaryContainer),
                ],
              ),
      ),
    );
  }
}

/// Kết quả là văn bản dài, kèm nút sao chép.
class OutputText extends StatelessWidget {
  const OutputText(this.value, {super.key, this.monospace = false});

  /// `null` hoặc rỗng khi chưa có gì để hiện.
  final String? value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      color: colors.primaryContainer,
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              value,
              key: const ValueKey('result'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colors.onPrimaryContainer,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ),
          CopyButton(value, color: colors.onPrimaryContainer),
        ],
      ),
    );
  }
}

class CopyButton extends StatelessWidget {
  const CopyButton(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.copy),
    color: color,
    tooltip: context.l10n.copyTooltip,
    onPressed: () async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) showMessage(context, context.l10n.copied);
    },
  );
}

/// Một dòng nhãn và giá trị; tự xuống dòng khi chữ lớn.
class ValueRow extends StatelessWidget {
  const ValueRow(this.label, this.value, {super.key, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 16,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// Tiêu đề của một dòng danh sách có số tiền; tiền tự xuống dòng khi chữ lớn.
/// Không dùng `ListTile.trailing`, vì số tiền dài ở cỡ chữ lớn chiếm hết chiều ngang.
class TitleWithAmount extends StatelessWidget {
  const TitleWithAmount(this.title, this.amount, {super.key});

  final String title;
  final String amount;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 16,
    children: [Text(title), Text(amount)],
  );
}

/// Chạy phép tính của core; lỗi được trả về để hiện ở ô nhập.
(T?, AppError?) compute<T>(T Function() run) {
  try {
    return (run(), null);
  } on AppError catch (e) {
    return (null, e);
  }
}

/// Mở một màn hình; trả về `true` nếu dữ liệu có thể đã đổi.
Future<bool> openPage(BuildContext context, Widget page) async {
  final changed = await Navigator.of(context)
      .push<bool>(MaterialPageRoute(builder: (_) => page));
  return changed ?? false;
}
