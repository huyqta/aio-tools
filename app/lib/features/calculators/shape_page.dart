import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../l10n/app_localizations.dart';

String? shapeLabel(AppLocalizations l10n, String id) => switch (id) {
  'rectangle' => l10n.shapeRectangle,
  'triangle' => l10n.shapeTriangle,
  'trapezoid' => l10n.shapeTrapezoid,
  'circle' => l10n.shapeCircle,
  'room' => l10n.shapeRoom,
  'box' => l10n.shapeBox,
  'cylinder' => l10n.shapeCylinder,
  'sphere' => l10n.shapeSphere,
  _ => null,
};

String? dimensionLabel(AppLocalizations l10n, String id) => switch (id) {
  'length' => l10n.dimLength,
  'width' => l10n.dimWidth,
  'height' => l10n.dimHeight,
  'side_a' => l10n.dimSideA,
  'side_b' => l10n.dimSideB,
  'side_c' => l10n.dimSideC,
  'base_a' => l10n.dimBaseA,
  'base_b' => l10n.dimBaseB,
  'diameter' => l10n.dimDiameter,
  _ => null,
};

String? measureLabel(AppLocalizations l10n, String id) => switch (id) {
  'area' => l10n.measureArea,
  'perimeter' => l10n.measurePerimeter,
  'floor' => l10n.measureFloor,
  'walls' => l10n.measureWalls,
  'volume' => l10n.measureVolume,
  'surface' => l10n.measureSurface,
  _ => null,
};

class ShapePage extends StatefulWidget {
  const ShapePage({super.key, required this.solid});

  final bool solid;

  @override
  State<ShapePage> createState() => _ShapePageState();
}

class _ShapePageState extends State<ShapePage> {
  late final List<ShapeInfo> _shapes = listShapes()
      .where((s) => s.isSolid == widget.solid)
      .toList();
  late ShapeInfo _shape = _shapes.first;
  final _fields = Fields({});
  String _unit = 'meter';

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const units = {
      'meter': 'm',
      'centimeter': 'cm',
      'millimeter': 'mm',
      'foot': 'ft',
    };
    final (measures, error) = compute(
      () => measureShape(
        shapeId: _shape.id,
        values: [for (final d in _shape.dimensions) _fields.number(context, d)],
        unitId: _unit,
      ),
    );
    final first = measures?.first;
    return ToolScaffold(
      toolId: widget.solid ? 'volume' : 'area',
      title: widget.solid ? l10n.toolVolume : l10n.toolArea,
      children: [
        FormColumn(
          children: [
            PickField(
              id: 'shape',
              label: l10n.shape,
              value: _shape,
              options: {
                for (final s in _shapes) s: shapeLabel(l10n, s.id) ?? s.id,
              },
              onChanged: (v) => setState(() => _shape = v),
            ),
            PickField(
              id: 'unit',
              label: l10n.lengthUnit,
              value: _unit,
              options: units,
              onChanged: (v) => setState(() => _unit = v),
            ),
            for (final d in _shape.dimensions)
              NumberField(
                fields: _fields,
                id: d,
                label: dimensionLabel(l10n, d) ?? d,
                suffix: units[_unit],
                error: error,
                errorMessage:
                    _shape.id == 'triangle' &&
                        error?.code == ErrorCode.outOfRange
                    ? l10n.errTriangle
                    : null,
                onChanged: () => setState(() {}),
              ),
          ],
        ),
        ResultPanel(
          label: first == null ? null : measureLabel(l10n, first.id),
          value: first == null
              ? null
              : '${context.number(first.value)} ${first.symbol}',
          details: [
            for (final m in measures?.skip(1) ?? const <MeasureResult>[])
              '${measureLabel(l10n, m.id)}: ${context.number(m.value)} ${m.symbol}',
          ],
        ),
        if (_shape.id == 'room') NoteText(l10n.noteRoom),
      ],
    );
  }
}
