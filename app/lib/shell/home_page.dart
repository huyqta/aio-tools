import 'package:material_ui/material_ui.dart';

import '../bridge/api/store.dart' as store;
import '../bridge/api/tools.dart';
import '../bridge/third_party/aio_app/model.dart';
import '../design/formats.dart';
import '../design/layout.dart';
import '../features/assets/asset_page.dart';
import '../features/assets/maintenance_page.dart';
import '../features/expenses/recurring_page.dart';
import '../features/food/food_page.dart';
import '../features/meters/meter_page.dart';
import '../features/settings/settings_page.dart';
import '../features/vehicles/vehicles_page.dart';
import '../platform/notifier.dart';
import 'tool_registry.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const _maxRecent = 4;

  final _query = TextEditingController();
  final _tools = listTools();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _query.dispose();
    super.dispose();
  }

  /// Mở lại ứng dụng vào hôm sau thì "Sắp tới" phải tính lại theo ngày mới.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    syncReminders(context.l10n);
  }

  Future<void> _open(Widget page) async {
    FocusScope.of(context).unfocus();
    await openPage(context, page);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const ValueKey('settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () => _open(const SettingsPage()),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                key: const ValueKey('search'),
                controller: _query,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: l10n.clearTooltip,
                          onPressed: () => setState(_query.clear),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: _query.text.trim().isEmpty
                    ? _browse(context)
                    : _results(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context) {
    final l10n = context.l10n;
    final entries = [
      for (final t in _tools)
        if (toolView(l10n, t.id) case final view?) searchEntry(t.id, view),
    ];
    final ids = searchTools(query: _query.text, entries: entries);
    if (ids.isEmpty) {
      return [EmptyState(icon: Icons.search_off, text: l10n.searchEmpty)];
    }
    return [for (final id in ids) ?_tile(context, id, 'result')];
  }

  List<Widget> _browse(BuildContext context) {
    final l10n = context.l10n;
    final reminders =
        compute(() => store.upcomingReminders(today: todayIso())).$1 ??
        const <Reminder>[];
    final favorites = compute(store.favoriteTools).$1 ?? const <String>[];
    final recent = (compute(store.recentTools).$1 ?? const <String>[])
        .where((id) => !favorites.contains(id))
        .take(_maxRecent);
    final categories = _tools.map((t) => t.category).toSet();
    return [
      if (reminders.isNotEmpty) SectionTitle(l10n.sectionUpcoming),
      for (final r in reminders) _reminder(context, r),
      if (favorites.isNotEmpty) SectionTitle(l10n.sectionFavorites),
      for (final id in favorites) ?_tile(context, id, 'favorite'),
      if (recent.isNotEmpty) SectionTitle(l10n.sectionRecent),
      for (final id in recent) ?_tile(context, id, 'recent'),
      for (final c in categories) ...[
        SectionTitle(categoryTitle(l10n, c)),
        for (final t in _tools)
          if (t.category == c) ?_tile(context, t.id, 'tool'),
      ],
    ];
  }

  Widget? _tile(BuildContext context, String id, String section) {
    final view = toolView(context.l10n, id);
    if (view == null) return null;
    return ListTile(
      key: ValueKey('$section-$id'),
      leading: Icon(view.icon),
      title: Text(view.title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _open(view.open(context)),
    );
  }

  Widget _reminder(BuildContext context, Reminder r) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      key: ValueKey('reminder-${r.title}'),
      leading: Icon(switch (r.kind) {
        ReminderKind.meterReading => Icons.electric_meter_outlined,
        ReminderKind.maintenance => Icons.event_repeat,
        ReminderKind.warrantyEnding => Icons.verified_outlined,
        ReminderKind.recurringPayment => Icons.autorenew,
        ReminderKind.vehicleInspection ||
        ReminderKind.vehicleInsurance => Icons.directions_car_outlined,
        ReminderKind.foodExpiring => Icons.kitchen_outlined,
      }),
      title: Text(reminderTitle(context.l10n, r)),
      subtitle: Text(
        '${dueText(context.l10n, r.daysLeft)}, ${context.date(r.dueOn)}',
        style: r.daysLeft < 0 ? TextStyle(color: colors.error) : null,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _open(switch (r.kind) {
        ReminderKind.meterReading => MeterPage(id: r.targetId),
        ReminderKind.maintenance => const MaintenancePage(),
        ReminderKind.warrantyEnding => AssetPage(id: r.targetId),
        ReminderKind.recurringPayment => const RecurringPage(),
        ReminderKind.vehicleInspection ||
        ReminderKind.vehicleInsurance => VehiclePage(id: r.targetId),
        ReminderKind.foodExpiring => const FoodPage(),
      }),
    );
  }
}
