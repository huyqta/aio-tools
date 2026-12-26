import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/reminder_prompt.dart';
import '../../l10n/app_localizations.dart';
import '../assets/asset_edit_page.dart';
import '../assets/asset_page.dart';

String _energyLabel(AppLocalizations l10n, VehicleEnergy e) => switch (e) {
  VehicleEnergy.petrol => l10n.energyPetrol,
  VehicleEnergy.diesel => l10n.energyDiesel,
  VehicleEnergy.electric => l10n.energyElectric,
};

String _unit(VehicleEnergy e) => e == VehicleEnergy.electric ? 'kWh' : 'L';

class VehiclesPage extends StatefulWidget {
  const VehiclesPage({super.key});

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (!mounted) return;
    setState(() {});
    final (vehicles, _) = compute(store.listVehicles);
    final hasDates = vehicles?.any(
      (v) =>
          v.vehicle.inspectionUntil != null || v.vehicle.insuranceUntil != null,
    );
    if (hasDates ?? false) await offerReminders(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vehicles = compute(store.listVehicles).$1 ?? const <VehicleView>[];
    return ToolScaffold(
      toolId: 'vehicles',
      title: l10n.toolVehicles,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.vehicleAdd),
        onPressed: () => _open(const VehicleEditPage()),
      ),
      children: [
        if (vehicles.isEmpty)
          EmptyState(
            icon: Icons.directions_car_outlined,
            text: l10n.vehicleEmpty,
          ),
        for (final v in vehicles)
          ListTile(
            key: ValueKey('vehicle-${v.name}'),
            title: Text(v.name),
            subtitle: Text(
              [
                if (v.vehicle.plate.isNotEmpty) v.vehicle.plate,
                if (v.odometer case final km?) '${context.number('$km')} km',
              ].join(', '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(VehiclePage(id: v.vehicle.id)),
          ),
      ],
    );
  }
}

class VehiclePage extends StatefulWidget {
  const VehiclePage({super.key, required this.id});

  final String id;

  @override
  State<VehiclePage> createState() => _VehiclePageState();
}

class _VehiclePageState extends State<VehiclePage> {
  late VehicleDetail _detail = store.vehicleDetail(id: widget.id);

  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (!mounted) return;
    final (detail, _) = compute(() => store.vehicleDetail(id: widget.id));
    if (detail == null) {
      Navigator.pop(context);
    } else {
      setState(() => _detail = detail);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final view = _detail.view;
    final vehicle = view.vehicle;
    final unit = _unit(vehicle.energy);
    return Scaffold(
      appBar: AppBar(
        title: Text(view.name),
        actions: [
          IconButton(
            key: const ValueKey('edit'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.edit,
            onPressed: () => _open(VehicleEditPage(view: view)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-fuel'),
        icon: const Icon(Icons.local_gas_station_outlined),
        label: Text(l10n.fuelAdd),
        onPressed: () => _open(_FuelPage(vehicle: vehicle)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            if (_detail.averagePer100Km case final average?)
              ResultPanel(
                label: l10n.vehicleAverage,
                value: '${context.number(average)} $unit/100 km',
                details: [
                  if (_detail.costPerKm case final cost?)
                    '${l10n.vehicleCostPerKm}: ${context.money(cost)}',
                ],
              )
            else
              ResultBanner(text: l10n.vehicleNeedTwoFull),
            if (vehicle.plate.isNotEmpty)
              ValueRow(l10n.vehiclePlate, vehicle.plate),
            if (view.odometer case final km?)
              ValueRow(l10n.fuelOdometer, '${context.number('$km')} km'),
            if (vehicle.inspectionUntil case final d?)
              ValueRow(l10n.vehicleInspection, context.date(d)),
            if (vehicle.insuranceUntil case final d?)
              ValueRow(l10n.vehicleInsurance, context.date(d)),
            if (_detail.totalFuelCost > 0)
              ValueRow(
                l10n.vehicleTotalFuel,
                context.money(_detail.totalFuelCost),
              ),
            ListTile(
              key: const ValueKey('service'),
              leading: const Icon(Icons.build_outlined),
              title: Text(l10n.vehicleService),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(AssetPage(id: vehicle.assetId)),
            ),
            if (_detail.fuel.isNotEmpty) SectionTitle(l10n.fuelHistory),
            for (final f in _detail.fuel)
              ListTile(
                key: ValueKey('fuel-${f.log.odometer}'),
                title: Text(
                  '${context.number(f.log.quantity)} $unit, ${context.money(f.log.cost)}',
                ),
                subtitle: Text(
                  [
                    context.date(f.log.filledOn),
                    '${context.number('${f.log.odometer}')} km',
                    if (f.per100Km case final rate?)
                      '${context.number(rate)} $unit/100 km',
                  ].join(', '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(_FuelPage(vehicle: vehicle, log: f.log)),
              ),
          ],
        ),
      ),
    );
  }
}

class VehicleEditPage extends StatefulWidget {
  const VehicleEditPage({super.key, this.view});

  final VehicleView? view;

  @override
  State<VehicleEditPage> createState() => _VehicleEditPageState();
}

class _VehicleEditPageState extends State<VehicleEditPage> {
  late final _old = widget.view?.vehicle;
  late final _fields = Fields({
    'name': widget.view?.name ?? '',
    'plate': _old?.plate ?? '',
  });
  late VehicleEnergy _energy = _old?.energy ?? VehicleEnergy.petrol;
  late String? _inspection = _old?.inspectionUntil;
  late String? _insurance = _old?.insuranceUntil;
  AppError? _error;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditScaffold(
      title: _old == null ? l10n.vehicleAdd : l10n.vehicleEdit,
      onSave: () => store.saveVehicle(
        vehicle: Vehicle(
          id: _old?.id ?? '',
          assetId: _old?.assetId ?? '',
          plate: _fields.text('plate'),
          energy: _energy,
          inspectionUntil: _inspection,
          insuranceUntil: _insurance,
        ),
        name: _fields.text('name'),
      ),
      onError: (e) => setState(() => _error = e),
      onDelete: _old == null ? null : () => store.deleteVehicle(id: _old.id),
      deleteBody: l10n.vehicleDeleteBody,
      children: [
        PlainTextField(
          fields: _fields,
          id: 'name',
          label: l10n.name,
          error: _error,
        ),
        PlainTextField(fields: _fields, id: 'plate', label: l10n.vehiclePlate),
        PickField(
          id: 'energy',
          label: l10n.vehicleEnergy,
          value: _energy,
          options: {
            for (final e in VehicleEnergy.values) e: _energyLabel(l10n, e),
          },
          onChanged: (v) => setState(() => _energy = v),
        ),
        DateField(
          id: 'inspection_until',
          label: l10n.vehicleInspection,
          value: _inspection,
          clearable: true,
          error: _error,
          onChanged: (d) => setState(() => _inspection = d),
        ),
        DateField(
          id: 'insurance_until',
          label: l10n.vehicleInsurance,
          value: _insurance,
          clearable: true,
          error: _error,
          onChanged: (d) => setState(() => _insurance = d),
        ),
      ],
    );
  }
}

class _FuelPage extends StatefulWidget {
  const _FuelPage({required this.vehicle, this.log});

  final Vehicle vehicle;
  final FuelLog? log;

  @override
  State<_FuelPage> createState() => _FuelPageState();
}

class _FuelPageState extends State<_FuelPage> {
  final _fields = Fields({});
  late String _day = widget.log?.filledOn ?? todayIso();
  late bool _full = widget.log?.isFull ?? true;
  bool _addExpense = false;
  AppError? _error;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final log = widget.log;
    if (_filled || log == null) return;
    _filled = true;
    _fields['odometer'].text = context.number('${log.odometer}');
    _fields['quantity'].text = context.number(log.quantity);
    _fields['cost'].text = context.number('${log.cost}');
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() => store.saveFuel(
    log: FuelLog(
      id: widget.log?.id ?? '',
      vehicleId: widget.vehicle.id,
      filledOn: _day,
      odometer: requireWhole(context, _fields, 'odometer'),
      quantity: _fields.number(context, 'quantity'),
      cost: requireWhole(context, _fields, 'cost'),
      isFull: _full,
    ),
    addExpense: _addExpense,
    today: todayIso(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final log = widget.log;
    Widget number(String id, String label, String suffix) => NumberField(
      fields: _fields,
      id: id,
      label: label,
      suffix: suffix,
      error: _error,
      showRequired: true,
      onChanged: () => setState(() => _error = null),
    );
    return EditScaffold(
      title: log == null ? l10n.fuelAdd : l10n.fuelEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: log == null ? null : () => store.deleteFuel(id: log.id),
      children: [
        DateField(
          id: 'filled_on',
          label: l10n.fuelDate,
          value: _day,
          lastDate: DateTime.now(),
          error: _error,
          onChanged: (d) => setState(() => _day = d!),
        ),
        number('odometer', l10n.fuelOdometer, 'km'),
        number('quantity', l10n.fuelQuantity, _unit(widget.vehicle.energy)),
        number('cost', l10n.fuelCost, '₫'),
        SwitchListTile(
          key: const ValueKey('full'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.fuelFull),
          subtitle: Text(l10n.fuelFullHelp),
          value: _full,
          onChanged: (v) => setState(() => _full = v),
        ),
        if (log == null)
          SwitchListTile(
            key: const ValueKey('add-expense'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.logAddExpense),
            value: _addExpense,
            onChanged: (v) => setState(() => _addExpense = v),
          ),
      ],
    );
  }
}
