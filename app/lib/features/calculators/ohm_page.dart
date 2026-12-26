import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class OhmPage extends StatefulWidget {
  const OhmPage({super.key});

  @override
  State<OhmPage> createState() => _OhmPageState();
}

class _OhmPageState extends State<OhmPage> {
  final _fields = Fields({});

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (CircuitResult? r, error) = compute(
      () => ohm(
        volts: _fields.number(context, 'volts'),
        amps: _fields.number(context, 'amps'),
        ohms: _fields.number(context, 'ohms'),
        watts: _fields.number(context, 'watts'),
      ),
    );
    final rows = [
      ('volts', l10n.ohmVolts, 'V', r?.volts),
      ('amps', l10n.ohmAmps, 'A', r?.amps),
      ('ohms', l10n.ohmOhms, 'Ω', r?.ohms),
      ('watts', l10n.ohmWatts, 'W', r?.watts),
    ];
    // Hai đại lượng còn thiếu là câu trả lời.
    final answers = [
      for (final (id, label, unit, value) in rows)
        if (value != null && _fields.text(id).isEmpty)
          '$label: ${context.number(value)} $unit',
    ];
    return ToolScaffold(
      toolId: 'ohm',
      title: l10n.toolOhm,
      children: [
        FormColumn(
          children: [
            Text(l10n.ohmHelp),
            for (final (id, label, unit, _) in rows)
              NumberField(
                fields: _fields,
                id: id,
                label: label,
                suffix: unit,
                error: error,
                onChanged: () => setState(() {}),
              ),
          ],
        ),
        OutputText(answers.join('\n')),
        NoteText(l10n.ohmNote),
      ],
    );
  }
}
