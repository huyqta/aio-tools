import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class RegexPage extends StatefulWidget {
  const RegexPage({super.key});

  @override
  State<RegexPage> createState() => _RegexPageState();
}

class _RegexPageState extends State<RegexPage> {
  static const _maxListed = 50;

  final _fields = Fields({});
  bool _ignoreCase = false;
  bool _multiLine = true;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = _fields.text('text');
    final (result, error) = compute(
      () => testRegex(
        pattern: _fields.text('pattern'),
        text: text,
        replacement: _fields.text('replacement'),
        ignoreCase: _ignoreCase,
        multiLine: _multiLine,
      ),
    );
    final problem = switch ((result?.errorAt, error)) {
      (final int at, _) => l10n.regexError(at),
      (_, final AppError e) when e.code != ErrorCode.required_ => errorText(
        l10n,
        e.code,
      ),
      _ => null,
    };
    final ready = result != null && result.errorAt == null && text.isNotEmpty;
    Widget field(
      String id,
      String label, {
      int maxLines = 1,
      String? helper,
      String? problem,
    }) => PlainTextField(
      fields: _fields,
      id: id,
      label: label,
      raw: true,
      maxLines: maxLines,
      helper: helper,
      errorMessage: problem,
      onChanged: () => setState(() {}),
    );
    return ToolScaffold(
      toolId: 'regex',
      title: l10n.toolRegex,
      children: [
        FormColumn(
          children: [
            field('pattern', l10n.regexPattern, maxLines: 3, problem: problem),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  key: const ValueKey('ignore-case'),
                  label: Text(l10n.regexIgnoreCase),
                  selected: _ignoreCase,
                  onSelected: (v) => setState(() => _ignoreCase = v),
                ),
                FilterChip(
                  key: const ValueKey('multi-line'),
                  label: Text(l10n.regexMultiLine),
                  selected: _multiLine,
                  onSelected: (v) => setState(() => _multiLine = v),
                ),
              ],
            ),
            field('text', l10n.textInput, maxLines: 8),
            field(
              'replacement',
              l10n.regexReplace,
              helper: l10n.regexReplaceHelp,
            ),
          ],
        ),
        if (ready) ...[
          SectionTitle(l10n.regexCount(result.total)),
          if (result.matches.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text.rich(
                _highlight(context, text, result.matches),
                key: const ValueKey('highlight'),
              ),
            ),
          for (final (i, m) in result.matches.take(_maxListed).indexed)
            if (m.groups.isNotEmpty)
              ListTile(
                dense: true,
                title: Text(
                  '${l10n.regexMatchAt(i + 1)}: ${text.substring(m.start, m.end)}',
                ),
                subtitle: Text(
                  [
                    for (final (n, g) in m.groups.indexed)
                      '\$${n + 1} = ${g ?? '∅'}',
                  ].join('\n'),
                ),
              ),
          if (_fields.text('replacement').isNotEmpty) ...[
            SectionTitle(l10n.regexReplaced),
            OutputText(result.replaced, monospace: true),
          ],
        ],
        NoteText(l10n.regexNote),
      ],
    );
  }

  /// Phần khớp được tô nền và gạch chân, để không chỉ phân biệt bằng màu.
  TextSpan _highlight(
    BuildContext context,
    String text,
    List<RegexMatch> matches,
  ) {
    final colors = Theme.of(context).colorScheme;
    final style = TextStyle(
      backgroundColor: colors.primaryContainer,
      color: colors.onPrimaryContainer,
      decoration: TextDecoration.underline,
    );
    final spans = <TextSpan>[];
    var at = 0;
    for (final m in matches) {
      spans
        ..add(TextSpan(text: text.substring(at, m.start)))
        ..add(TextSpan(text: text.substring(m.start, m.end), style: style));
      at = m.end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return TextSpan(children: spans);
  }
}
