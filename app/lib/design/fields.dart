import 'package:material_ui/material_ui.dart';

import '../bridge/third_party/aio_app/model.dart';
import 'errors.dart';
import 'formats.dart';

/// Các ô nhập của một màn hình, gọi theo ID. ID trùng với `AppError.field` của core,
/// nên lỗi tự hiện đúng ô.
class Fields {
  Fields(Map<String, String> initial)
    : _controllers = {
        for (final e in initial.entries)
          e.key: TextEditingController(text: e.value),
      };

  final Map<String, TextEditingController> _controllers;

  TextEditingController operator [](String id) =>
      _controllers.putIfAbsent(id, TextEditingController.new);

  String text(String id) => this[id].text;

  /// Số ở dạng chuẩn cho core.
  String number(BuildContext context, String id) =>
      context.numbers.toCanonical(text(id));

  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
  }
}

/// Khoảng cách giữa các ô trong biểu mẫu.
class FormColumn extends StatelessWidget {
  const FormColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: children,
    ),
  );
}

class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.fields,
    required this.id,
    required this.label,
    required this.onChanged,
    this.suffix,
    this.helper,
    this.error,
    this.errorMessage,
    this.showRequired = false,
    this.autofocus = false,
  });

  final Fields fields;
  final String id;
  final String label;
  final String? suffix;
  final String? helper;
  final AppError? error;

  /// Thay cho câu mặc định khi mã lỗi có nghĩa riêng ở màn hình này.
  final String? errorMessage;

  /// Máy tính cập nhật liên tục không báo đỏ ô còn trống; biểu mẫu thì có.
  final bool showRequired;
  final bool autofocus;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final mine = error?.field == id ? error : null;
    final hidden = mine?.code == ErrorCode.required_ && !showRequired;
    return TextField(
      key: ValueKey('field-$id'),
      controller: fields[id],
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        helperText: helper,
        helperMaxLines: 3,
        errorMaxLines: 3,
        errorText: mine == null || hidden
            ? null
            : errorMessage ??
                  errorText(
                    context.l10n,
                    mine.code,
                    example: context.number('1234.5'),
                  ),
      ),
      onChanged: (_) => onChanged(),
    );
  }
}

class PlainTextField extends StatelessWidget {
  const PlainTextField({
    super.key,
    required this.fields,
    required this.id,
    required this.label,
    this.helper,
    this.error,
    this.maxLines = 1,
    this.obscure = false,
    this.raw = false,
    this.hint,
    this.errorMessage,
    this.onChanged,
  });

  final Fields fields;
  final String id;
  final String label;
  final String? helper;
  final AppError? error;
  final int maxLines;
  final bool obscure;

  /// Mã hoặc dữ liệu: tắt tự sửa chữ và tự viết hoa.
  final bool raw;
  final String? hint;

  /// Thay cho câu mặc định của [error].
  final String? errorMessage;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    key: ValueKey('field-$id'),
    controller: fields[id],
    minLines: 1,
    maxLines: maxLines,
    obscureText: obscure,
    autocorrect: !obscure && !raw,
    enableSuggestions: !obscure && !raw,
    textCapitalization: obscure || raw
        ? TextCapitalization.none
        : TextCapitalization.sentences,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 4,
      errorMaxLines: 3,
      hintText: hint,
      hintMaxLines: 4,
      errorText:
          errorMessage ??
          (error?.field == id ? errorText(context.l10n, error!.code) : null),
    ),
    onChanged: (_) => onChanged?.call(),
  );
}

class PickField<T> extends StatelessWidget {
  const PickField({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helper,
    this.errorMessage,
  });

  final String id;
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final String? helper;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: ValueKey('pick-$id'),
    child: DropdownButtonFormField<T>(
      key: ValueKey(value),
      initialValue: options.containsKey(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 3,
        errorText: errorMessage,
        errorMaxLines: 3,
      ),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => onChanged(v as T),
    ),
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.onChanged,
    this.error,
    this.clearable = false,
    this.lastDate,
  });

  final String id;
  final String label;

  /// `YYYY-MM-DD`
  final String? value;
  final ValueChanged<String?> onChanged;
  final AppError? error;
  final bool clearable;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return InkWell(
      key: ValueKey('date-$id'),
      onTap: () async {
        final last = lastDate ?? DateTime(2200, 12, 31);
        final initial = value == null ? DateTime.now() : DateTime.parse(value);
        final picked = await showDatePicker(
          context: context,
          initialDate: initial.isAfter(last) ? last : initial,
          firstDate: DateTime(1900),
          lastDate: last,
        );
        if (picked != null) onChanged(isoDate(picked));
      },
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          errorText: error?.field == id
              ? errorText(context.l10n, error!.code)
              : null,
          errorMaxLines: 3,
          suffixIcon: clearable && value != null
              ? IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: context.l10n.notSet,
                  onPressed: () => onChanged(null),
                )
              : const Icon(Icons.calendar_today_outlined),
        ),
        child: value == null ? null : Text(context.date(value)),
      ),
    );
  }
}
