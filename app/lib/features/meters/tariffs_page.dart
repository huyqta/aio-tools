import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../l10n/app_localizations.dart';

String tariffName(AppLocalizations l10n, TariffView t) =>
    t.isBuiltin ? l10n.tariffBuiltin : t.name;

class TariffsPage extends StatefulWidget {
  const TariffsPage({super.key, required this.utility});

  final Utility utility;

  @override
  State<TariffsPage> createState() => _TariffsPageState();
}

class _TariffsPageState extends State<TariffsPage> {
  Future<void> _edit(TariffView? tariff) async {
    await openPage(
      context,
      TariffEditPage(utility: widget.utility, tariff: tariff),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (tariffs, _) = compute(
      () => store.listTariffs(utility: widget.utility),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tariffs)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-tariff'),
        icon: const Icon(Icons.add),
        label: Text(l10n.tariffNew),
        onPressed: () => _edit(null),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            NoteText(l10n.tariffNewHelp),
            for (final t in tariffs ?? const <TariffView>[])
              if (t.isBuiltin)
                ExpansionTile(
                  title: Text(tariffName(l10n, t)),
                  children: [
                    for (final v in t.versions.reversed)
                      _VersionView(version: v),
                  ],
                )
              else
                ListTile(
                  title: Text(t.name),
                  subtitle: Text(
                    t.versions
                        .map(
                          (v) => l10n.billFrom(context.date(v.effectiveFrom)),
                        )
                        .join('\n'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _edit(t),
                ),
          ],
        ),
      ),
    );
  }
}

class _VersionView extends StatelessWidget {
  const _VersionView({required this.version});

  final TariffVersion version;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.billFrom(context.date(version.effectiveFrom))),
        for (final (i, tier) in version.tiers.indexed)
          ValueRow(
            '${l10n.billTier(i + 1)}: '
            '${tier.upTo == null ? l10n.tariffTierLast : '${l10n.tariffTierLimit} ${context.number(tier.upTo!)}'}',
            context.money(tier.price),
          ),
        ValueRow(l10n.tariffVat, '${context.number(version.vatPercent)}%'),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Một đợt giá đang sửa. Bậc cuối không có mức trên.
class _Draft {
  _Draft(this.effectiveFrom, String vat, List<(String, String)> tiers)
    : vat = TextEditingController(text: vat),
      tiers = [
        for (final (limit, price) in tiers)
          (
            TextEditingController(text: limit),
            TextEditingController(text: price),
          ),
      ];

  String effectiveFrom;
  final TextEditingController vat;
  final List<(TextEditingController, TextEditingController)> tiers;
}

class TariffEditPage extends StatefulWidget {
  const TariffEditPage({super.key, required this.utility, this.tariff});

  final Utility utility;
  final TariffView? tariff;

  @override
  State<TariffEditPage> createState() => _TariffEditPageState();
}

class _TariffEditPageState extends State<TariffEditPage> {
  late final _fields = Fields({'name': widget.tariff?.name ?? ''});
  List<_Draft>? _loaded;
  AppError? _error;

  List<_Draft> get _drafts => _loaded!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loaded ??= [
      for (final v in widget.tariff?.versions ?? const <TariffVersion>[])
        _Draft(v.effectiveFrom, context.number(v.vatPercent), [
          for (final t in v.tiers)
            (
              t.upTo == null ? '' : context.number(t.upTo!),
              context.number(t.price),
            ),
        ]),
      // Đủ xa để tính được cả các kỳ cũ nhập bù.
      if (widget.tariff == null) _Draft('2020-01-01', '0', [('', '')]),
    ];
  }

  @override
  void dispose() {
    _fields.dispose();
    for (final d in _drafts) {
      d.vat.dispose();
      for (final (limit, price) in d.tiers) {
        limit.dispose();
        price.dispose();
      }
    }
    super.dispose();
  }

  void _save() {
    String canonical(TextEditingController c) =>
        context.numbers.toCanonical(c.text);
    store.saveTariff(
      tariff: Tariff(
        id: widget.tariff?.id ?? '',
        name: _fields.text('name'),
        utility: widget.utility,
      ),
      versions: [
        for (final d in _drafts)
          TariffVersion(
            id: '',
            tariffId: '',
            effectiveFrom: d.effectiveFrom,
            vatPercent: canonical(d.vat),
            tiers: [
              for (final (i, (limit, price)) in d.tiers.indexed)
                TariffTier(
                  upTo: i == d.tiers.length - 1 ? null : canonical(limit),
                  price: canonical(price),
                ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tariff = widget.tariff;
    return EditScaffold(
      title: tariff == null ? l10n.tariffNew : l10n.tariffEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: tariff == null ? null : () => store.deleteTariff(id: tariff.id),
      children: [
        PlainTextField(
          fields: _fields,
          id: 'name',
          label: l10n.name,
          error: _error,
        ),
        Text(
          l10n.tariffTiersHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        for (final (i, d) in _drafts.indexed) ..._version(context, i, d),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.tariffAddVersion),
          onPressed: () => setState(() {
            final last = _drafts.last;
            // Đợt mới thường chỉ đổi giá, nên chép lại các bậc cũ.
            _drafts.add(
              _Draft(todayIso(), last.vat.text, [
                for (final (limit, price) in last.tiers)
                  (limit.text, price.text),
              ]),
            );
          }),
        ),
      ],
    );
  }

  List<Widget> _version(BuildContext context, int index, _Draft d) {
    final l10n = context.l10n;
    final unit = widget.utility == Utility.electricity ? 'kWh' : 'm³';
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    return [
      DateField(
        id: 'effective$index',
        label: l10n.tariffEffective,
        value: d.effectiveFrom,
        onChanged: (v) => setState(() => d.effectiveFrom = v!),
      ),
      for (final (i, (limit, price)) in d.tiers.indexed)
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: i == d.tiers.length - 1
                  ? Text(l10n.tariffTierLast)
                  : TextField(
                      key: ValueKey('limit$index-$i'),
                      controller: limit,
                      keyboardType: keyboard,
                      decoration: InputDecoration(
                        labelText: l10n.tariffTierLimit,
                        suffixText: unit,
                      ),
                    ),
            ),
            Expanded(
              child: TextField(
                key: ValueKey('price$index-$i'),
                controller: price,
                keyboardType: keyboard,
                decoration: InputDecoration(
                  labelText: l10n.tariffTierPrice,
                  suffixText: '₫',
                ),
              ),
            ),
            if (d.tiers.length > 1 && i < d.tiers.length - 1)
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.tariffRemoveTier,
                onPressed: () => setState(() => d.tiers.removeAt(i)),
              ),
          ],
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: ValueKey('add-tier$index'),
          icon: const Icon(Icons.add),
          label: Text(l10n.tariffAddTier),
          onPressed: () => setState(
            () => d.tiers.insert(d.tiers.length - 1, (
              TextEditingController(),
              TextEditingController(),
            )),
          ),
        ),
      ),
      TextField(
        key: ValueKey('vat$index'),
        controller: d.vat,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: l10n.tariffVat, suffixText: '%'),
      ),
      if (_drafts.length > 1)
        TextButton(
          onPressed: () => setState(() => _drafts.removeAt(index)),
          child: Text(l10n.tariffRemoveVersion),
        ),
      const Divider(),
    ];
  }
}
