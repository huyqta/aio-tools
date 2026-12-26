import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/reminder_prompt.dart';
import '../../platform/authenticator.dart';
import '../../platform/files.dart';
import '../../platform/notifier.dart';
import '../../shell/app_lock.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _busy = false;

  /// Chạy việc tốn thời gian; lỗi của core thành thông báo.
  Future<void> _run(Future<String?> Function() work) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    String? message;
    try {
      message = await work();
    } on AppError catch (e) {
      message = errorText(l10n, e.code);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'backup'),
      );
      message = l10n.errStorage;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) showMessage(context, message);
  }

  /// Bật hay tắt đều phải xác nhận được danh tính trước.
  Future<void> _setLock(bool enabled) async {
    final l10n = context.l10n;
    final available = await authenticator.isAvailable();
    if (!mounted) return;
    if (enabled && !available) {
      showMessage(context, l10n.lockUnavailable);
      return;
    }
    if (available && !await authenticator.authenticate(l10n)) return;
    if (!mounted) return;
    attempt(
      context,
      () => store.setSetting(key: lockSetting, value: enabled ? 'on' : 'off'),
    );
    setState(() {});
  }

  Future<void> _export() async {
    final l10n = context.l10n;
    final password = await _askPassword(create: true);
    if (password == null) return;
    await _run(() async {
      final file = await store.exportBackup(password: password);
      final saved = await files.save(
        'aio-${todayIso()}.aiobak',
        file,
        'application/octet-stream',
      );
      return saved ? l10n.backupDone : null;
    });
  }

  Future<void> _import() async {
    final l10n = context.l10n;
    Uint8List? file;
    await _run(() async {
      file = await files.open();
      return null;
    });
    if (file == null || !mounted) return;
    final password = await _askPassword(create: false);
    if (password == null || !mounted) return;
    final sure = await confirm(
      context,
      title: l10n.backupImportTitle,
      body: l10n.backupImportBody,
      action: l10n.backupImportAction,
    );
    if (!sure) return;
    await _run(() async {
      await store.importBackup(file: file!, password: password);
      await syncReminders(l10n);
      return l10n.backupRestored;
    });
  }

  Future<void> _erase() async {
    final l10n = context.l10n;
    final sure = await confirm(
      context,
      title: l10n.eraseAll,
      body: l10n.eraseAllBody,
      action: l10n.delete,
    );
    if (!sure) return;
    await _run(() async {
      await store.eraseAll();
      await syncReminders(l10n);
      return l10n.eraseDone;
    });
  }

  Future<String?> _askPassword({required bool create}) => showDialog<String>(
    context: context,
    builder: (_) => _PasswordDialog(create: create),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          children: [
            if (_busy) const LinearProgressIndicator(),
            SwitchListTile(
              key: const ValueKey('reminders'),
              title: Text(l10n.settingsReminders),
              subtitle: Text(l10n.settingsRemindersHelp),
              value: remindersEnabled,
              onChanged: (v) async {
                await setReminders(context, v);
                if (mounted) setState(() {});
              },
            ),
            SwitchListTile(
              key: const ValueKey('app-lock'),
              title: Text(l10n.lockSetting),
              subtitle: Text(l10n.lockSettingHelp),
              value: lockEnabled,
              onChanged: _setLock,
            ),
            SectionTitle(l10n.settingsData),
            NoteText(l10n.settingsDataHelp),
            ListTile(
              key: const ValueKey('backup-export'),
              enabled: !_busy,
              leading: const Icon(Icons.upload_file),
              title: Text(l10n.backupExport),
              subtitle: Text(l10n.backupExportHelp),
              onTap: _export,
            ),
            ListTile(
              key: const ValueKey('backup-import'),
              enabled: !_busy,
              leading: const Icon(Icons.restore_page_outlined),
              title: Text(l10n.backupImport),
              subtitle: Text(l10n.backupImportHelp),
              onTap: _import,
            ),
            ListTile(
              key: const ValueKey('erase'),
              enabled: !_busy,
              leading: Icon(
                Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(l10n.eraseAll),
              onTap: _erase,
            ),
            SectionTitle(l10n.about),
            NoteText(l10n.aboutPrivacy),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.licenses),
              onTap: () =>
                  showLicensePage(context: context, applicationName: 'AIO'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.create});

  final bool create;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _fields = Fields({'password': '', 'repeat': ''});
  String? _problem;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final password = _fields.text('password');
    if (widget.create && password.characters.length < 8) {
      setState(() => _problem = l10n.errWeakPassword);
    } else if (widget.create && password != _fields.text('repeat')) {
      setState(() => _problem = l10n.backupPasswordMismatch);
    } else {
      Navigator.pop(context, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.backupPassword),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (widget.create) Text(l10n.backupPasswordNew),
          PlainTextField(
            fields: _fields,
            id: 'password',
            label: l10n.backupPassword,
            obscure: true,
          ),
          if (widget.create)
            PlainTextField(
              fields: _fields,
              id: 'repeat',
              label: l10n.backupPasswordRepeat,
              obscure: true,
            ),
          if (_problem != null)
            Text(
              _problem!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('password-ok'),
          onPressed: _submit,
          child: Text(l10n.continueAction),
        ),
      ],
    );
  }
}
