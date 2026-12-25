import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../bridge/api/unit_converter.dart';
import '../../design/layout.dart';
import '../../design/locale_number.dart';
import '../../l10n/app_localizations.dart';
import 'labels.dart';

/// Cặp đơn vị mở sẵn: đơn vị nước ngoài sang đơn vị quen dùng ở Việt Nam.
const defaultUnits = {
  'length': ('foot', 'centimeter'),
  'mass': ('pound', 'kilogram'),
  'area': ('square_foot', 'square_meter'),
  'volume': ('us_cup', 'milliliter'),
  'temperature': ('fahrenheit', 'celsius'),
  'pressure': ('psi', 'bar'),
  'speed': ('mile_per_hour', 'kilometer_per_hour'),
  'energy': ('btu', 'kilowatt_hour'),
  'data': ('gigabyte', 'gibibyte'),
};

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key, required this.quantity});

  final QuantityInfo quantity;

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _input = TextEditingController(text: '1');
  final _scroll = ScrollController();
  late String _from;
  late bool _favorite;
  late String _to;

  @override
  void initState() {
    super.initState();
    _favorite = recordUse('unit.${widget.quantity.id}');
    final units = widget.quantity.units;
    final (from, to) =
        defaultUnits[widget.quantity.id] ?? (units.first.id, units.last.id);
    _from = from;
    _to = to;
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  UnitInfo _unit(String id) =>
      widget.quantity.units.firstWhere((u) => u.id == id);

  void _swap() => setState(() {
    final from = _from;
    _from = _to;
    _to = from;
  });

  /// Thẻ kết quả nằm ở đầu trang, nên cuộn lên để người dùng thấy thay đổi.
  void _pickFromList(String id) {
    setState(() => _to = id);
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = LocaleNumber(l10n.localeName);

    List<Conversion> results = const [];
    ConvertError? error;
    try {
      results = convertToAll(
        value: numbers.toCanonical(_input.text),
        fromUnit: _from,
      );
    } on ConvertError catch (e) {
      error = e;
    }
    final byUnit = {
      for (final r in results)
        r.unitId: numbers.format(r.digits, exponent: r.exponent),
    };
    final note = quantityNote(l10n, widget.quantity.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          quantityLabel(l10n, widget.quantity.id) ?? widget.quantity.id,
        ),
        actions: [
          FavoriteButton(
            toolId: 'unit.${widget.quantity.id}',
            initial: _favorite,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                key: const ValueKey('input'),
                controller: _input,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                  signed: widget.quantity.allowsNegative,
                ),
                style: Theme.of(context).textTheme.headlineSmall,
                decoration: InputDecoration(
                  labelText: l10n.inputLabel,
                  suffixText: _unit(_from).symbol,
                  errorText: _errorText(l10n, numbers, error),
                  errorMaxLines: 3,
                  suffixIcon: _input.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: l10n.clearTooltip,
                          onPressed: () => setState(_input.clear),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _UnitPicker(
                      key: const ValueKey('from'),
                      label: l10n.fromLabel,
                      units: widget.quantity.units,
                      selected: _from,
                      onSelected: (id) => setState(() => _from = id),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('swap'),
                    icon: const Icon(Icons.swap_horiz),
                    tooltip: l10n.swapTooltip,
                    onPressed: _swap,
                  ),
                  Expanded(
                    child: _UnitPicker(
                      key: const ValueKey('to'),
                      label: l10n.toLabel,
                      units: widget.quantity.units,
                      selected: _to,
                      onSelected: (id) => setState(() => _to = id),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _ResultCard(
              // Nhắc lại số đã hiểu, để "1.500" không bị nhầm giữa 1500 và 1,5.
              source: byUnit[_from] == null
                  ? null
                  : '${byUnit[_from]} ${_unit(_from).symbol} =',
              result: byUnit[_to],
              symbol: _unit(_to).symbol,
            ),
            if (byUnit.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.allUnitsTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              for (final unit in widget.quantity.units)
                if (unit.id != _from && unit.id != _to)
                  ListTile(
                    key: ValueKey('row-${unit.id}'),
                    title: Text('${byUnit[unit.id]} ${unit.symbol}'),
                    subtitle: Text(unitLabel(l10n, unit.id) ?? unit.id),
                    onTap: () => _pickFromList(unit.id),
                  ),
            ],
            if (note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(note, style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

String? _errorText(
  AppLocalizations l10n,
  LocaleNumber numbers,
  ConvertError? error,
) => switch (error) {
  // Ô trống không phải lỗi; thẻ kết quả đã có gợi ý.
  null || ConvertError.emptyInput => null,
  ConvertError.invalidNumber => l10n.errorInvalidNumber(
    numbers.format('1234.5'),
  ),
  ConvertError.numberTooLong => l10n.errorNumberTooLong,
  ConvertError.negativeNotAllowed => l10n.errorNegative,
  ConvertError.belowAbsoluteZero => l10n.errorAbsoluteZero,
  ConvertError.outOfRange => l10n.errorOutOfRange,
  ConvertError.unknownUnit => l10n.errorUnexpected,
};

class _UnitPicker extends StatelessWidget {
  const _UnitPicker({
    super.key,
    required this.label,
    required this.units,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<UnitInfo> units;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String name(UnitInfo u) => unitLabel(l10n, u.id) ?? u.id;
    return DropdownButtonFormField<String>(
      // Key theo giá trị để ô chọn cập nhật khi bấm đảo chiều.
      key: ValueKey(selected),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final unit in units)
          DropdownMenuItem(
            value: unit.id,
            child: Text(
              '${name(unit)} (${unit.symbol})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (id) {
        if (id != null) onSelected(id);
      },
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.source,
    required this.result,
    required this.symbol,
  });

  final String? source;
  final String? result;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final result = this.result;
    return Container(
      color: colors.primaryContainer,
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.onPrimaryContainer),
        child: result == null
            ? Text(l10n.resultHint)
            : Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(source ?? ''),
                          Text(
                            '$result $symbol',
                            key: const ValueKey('result'),
                            style: text.headlineMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    color: colors.onPrimaryContainer,
                    tooltip: l10n.copyTooltip,
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: result));
                      messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(l10n.copied)));
                    },
                  ),
                ],
              ),
      ),
    );
  }
}
