import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../l10n/app_localizations.dart';

/// Khung chung: một ô nhập, vài nút chọn chế độ và một ô kết quả.
class _ConvertPage<T> extends StatefulWidget {
  const _ConvertPage({
    super.key,
    required this.toolId,
    required this.title,
    required this.modes,
    required this.convert,
    this.note,
  });

  final String toolId;
  final String title;
  final Map<T, String> modes;

  /// Trả về kết quả, hoặc câu báo lỗi để hiện dưới ô nhập.
  final (String?, String?) Function(AppLocalizations, String text, T mode)
  convert;
  final String? note;

  @override
  State<_ConvertPage<T>> createState() => _ConvertPageState<T>();
}

class _ConvertPageState<T> extends State<_ConvertPage<T>> {
  final _fields = Fields({'text': ''});
  late T _mode = widget.modes.keys.first;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = _fields.text('text');
    final (result, problem) = text.trim().isEmpty
        ? (null, null)
        : widget.convert(l10n, text, _mode);
    return ToolScaffold(
      toolId: widget.toolId,
      title: widget.title,
      children: [
        FormColumn(
          children: [
            SegmentedButton<T>(
              segments: [
                for (final m in widget.modes.entries)
                  ButtonSegment(value: m.key, label: Text(m.value)),
              ],
              selected: {_mode},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            PlainTextField(
              fields: _fields,
              id: 'text',
              label: l10n.textInput,
              maxLines: 10,
              raw: true,
              errorMessage: problem,
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        OutputText(result, monospace: true),
        if (widget.note case final note?) NoteText(note),
      ],
    );
  }
}

class JsonPage extends StatelessWidget {
  const JsonPage({super.key});

  @override
  Widget build(BuildContext context) => _ConvertPage<bool>(
    toolId: 'json',
    title: context.l10n.toolJson,
    modes: {false: context.l10n.jsonPretty, true: context.l10n.jsonCompact},
    convert: (l10n, text, compact) {
      final r = formatJson(text: text, compact: compact);
      return (
        r.output,
        r.output == null ? l10n.jsonError(r.line, r.column) : null,
      );
    },
  );
}

class Base64Page extends StatelessWidget {
  const Base64Page({super.key});

  @override
  Widget build(BuildContext context) => _ConvertPage<bool>(
    toolId: 'base64',
    title: context.l10n.toolBase64,
    modes: {false: context.l10n.base64Encode, true: context.l10n.base64Decode},
    note: context.l10n.base64Note,
    convert: (l10n, text, decode) {
      if (!decode) return (base64Encode(text: text), null);
      final (result, error) = compute(() => base64Decode(text: text));
      return (result, error == null ? null : errorText(l10n, error.code));
    },
  );
}

class HashPage extends StatelessWidget {
  const HashPage({super.key});

  @override
  Widget build(BuildContext context) => _ConvertPage<bool>(
    toolId: 'hash',
    title: context.l10n.toolHash,
    modes: const {false: 'SHA-256', true: 'SHA-512'},
    convert: (_, text, sha512) => (hashText(text: text, sha512: sha512), null),
  );
}

String _operationLabel(AppLocalizations l10n, TextOperation o) => switch (o) {
  TextOperation.uppercase => l10n.textUpper,
  TextOperation.lowercase => l10n.textLower,
  TextOperation.titleCase => l10n.textTitle,
  TextOperation.removeAccents => l10n.textNoAccents,
  TextOperation.tidySpaces => l10n.textTidy,
  TextOperation.sortLines => l10n.textSort,
  TextOperation.uniqueLines => l10n.textUnique,
};

class TextPage extends StatefulWidget {
  const TextPage({super.key});

  @override
  State<TextPage> createState() => _TextPageState();
}

class _TextPageState extends State<TextPage> {
  final _fields = Fields({'text': ''});
  TextOperation? _operation;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = _fields.text('text');
    final stats = textStats(text: text);
    final operation = _operation;
    return ToolScaffold(
      toolId: 'text',
      title: l10n.toolText,
      children: [
        FormColumn(
          children: [
            PlainTextField(
              fields: _fields,
              id: 'text',
              label: l10n.textInput,
              maxLines: 10,
              onChanged: () => setState(() {}),
            ),
            Text(
              l10n.textCounts(
                stats.words,
                stats.characters,
                stats.withoutSpaces,
                stats.lines,
              ),
              key: const ValueKey('counts'),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final o in TextOperation.values)
                  ChoiceChip(
                    key: ValueKey('operation-${o.name}'),
                    label: Text(_operationLabel(l10n, o)),
                    selected: _operation == o,
                    onSelected: (on) =>
                        setState(() => _operation = on ? o : null),
                  ),
              ],
            ),
          ],
        ),
        if (operation != null)
          OutputText(
            text.isEmpty
                ? null
                : transformText(text: text, operation: operation),
          ),
      ],
    );
  }
}

class UuidPage extends StatefulWidget {
  const UuidPage({super.key});

  @override
  State<UuidPage> createState() => _UuidPageState();
}

class _UuidPageState extends State<UuidPage> {
  bool _ordered = false;
  late String _uuid = newUuid(timeOrdered: _ordered);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ToolScaffold(
      toolId: 'uuid',
      title: l10n.toolUuid,
      children: [
        FormColumn(
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.uuidRandom)),
                ButtonSegment(value: true, label: Text(l10n.uuidOrdered)),
              ],
              selected: {_ordered},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _ordered = s.first;
                _uuid = newUuid(timeOrdered: _ordered);
              }),
            ),
          ],
        ),
        OutputText(_uuid, monospace: true),
        _AgainButton(
          label: l10n.generateAgain,
          onPressed: () =>
              setState(() => _uuid = newUuid(timeOrdered: _ordered)),
        ),
      ],
    );
  }
}

class _AgainButton extends StatelessWidget {
  const _AgainButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: FilledButton.icon(
      key: const ValueKey('again'),
      icon: const Icon(Icons.refresh),
      label: Text(label),
      onPressed: onPressed,
    ),
  );
}

class PasswordPage extends StatefulWidget {
  const PasswordPage({super.key});

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<PasswordPage> {
  int _length = 16;
  bool _symbols = true;
  late String? _password = _generate();

  String? _generate() =>
      compute(() => generatePassword(length: _length, symbols: _symbols)).$1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ToolScaffold(
      toolId: 'password',
      title: l10n.toolPassword,
      children: [
        OutputText(_password, monospace: true),
        _AgainButton(
          label: l10n.passwordAgain,
          onPressed: () => setState(() => _password = _generate()),
        ),
        FormColumn(
          children: [
            Text(l10n.passwordLength(_length)),
            Slider(
              key: const ValueKey('length'),
              value: _length.toDouble(),
              min: 8,
              max: 64,
              divisions: 56,
              label: '$_length',
              onChanged: (v) => setState(() {
                _length = v.round();
                _password = _generate();
              }),
            ),
            SwitchListTile(
              key: const ValueKey('symbols'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.passwordSymbols),
              value: _symbols,
              onChanged: (v) => setState(() {
                _symbols = v;
                _password = _generate();
              }),
            ),
          ],
        ),
        NoteText(l10n.passwordNote),
      ],
    );
  }
}

class TimestampPage extends StatefulWidget {
  const TimestampPage({super.key});

  @override
  State<TimestampPage> createState() => _TimestampPageState();
}

class _TimestampPageState extends State<TimestampPage> {
  final _fields = Fields({
    'text': '${DateTime.now().millisecondsSinceEpoch ~/ 1000}',
  });

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (millis, error) = compute(
      () => parseTimestamp(text: _fields.text('text')),
    );
    final at = millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(millis);
    return ToolScaffold(
      toolId: 'timestamp',
      title: l10n.toolTimestamp,
      children: [
        FormColumn(
          children: [
            PlainTextField(
              fields: _fields,
              id: 'text',
              label: l10n.timestampInput,
              raw: true,
              errorMessage: error == null || error.code == ErrorCode.required_
                  ? null
                  : errorText(l10n, error.code),
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        ResultPanel(
          label: l10n.timestampLocal,
          value: at == null
              ? null
              : '${isoDate(at)} ${isoMinute(at).substring(11)}:${'${at.second}'.padLeft(2, '0')}',
        ),
        if (at != null) ...[
          const SizedBox(height: 8),
          ValueRow('UTC', at.toUtc().toIso8601String()),
          ValueRow(
            l10n.timestampSeconds,
            '${(at.millisecondsSinceEpoch / 1000).floor()}',
          ),
          ValueRow(l10n.timestampMillis, '${at.millisecondsSinceEpoch}'),
        ],
      ],
    );
  }
}
