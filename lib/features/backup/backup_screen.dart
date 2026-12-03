// T1-13 backup export and restore: one screen, reached from the settings and,
// on a new phone, from the first-run setup (restore only).
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import '../../core/clock.dart';
import '../../core/logger.dart';
import '../../data/backup/backup.dart';
import '../../data/backup/backup_format.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'providers.dart';

const minPassphraseLength = 8;

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(farmProvider),
    (farm) => _Backup(hasData: farm != null),
  );
}

class _Backup extends ConsumerStatefulWidget {
  const _Backup({required this.hasData});

  /// False before the first-run setup: there is nothing to export.
  final bool hasData;

  @override
  ConsumerState<_Backup> createState() => _BackupState();
}

class _BackupState extends ConsumerState<_Backup> {
  final _passphrase = TextEditingController();
  final _again = TextEditingController();
  bool _protect = false;
  bool _busy = false;

  @override
  void dispose() {
    _passphrase.dispose();
    _again.dispose();
    super.dispose();
  }

  void _say(ScaffoldMessengerState messenger, String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(duration: const Duration(seconds: 8), content: Text(text)),
    );

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(backupControllerProvider);
    final passphrase = _protect ? _passphrase.text : null;
    if (passphrase != null) {
      if (passphrase.length < minPassphraseLength) {
        return _say(messenger, l10n.backupPassphraseShort(minPassphraseLength));
      }
      if (passphrase != _again.text) {
        return _say(messenger, l10n.backupPassphraseMismatch);
      }
    }
    setState(() => _busy = true);
    try {
      final status = await controller.export(passphrase);
      _say(messenger, switch (status) {
        ShareResultStatus.success => l10n.backupSent,
        ShareResultStatus.dismissed => l10n.backupNotSent,
        ShareResultStatus.unavailable => l10n.backupShareUnknown,
      });
    } catch (error, stack) {
      Logger().error('backup failed', error, stack);
      _say(
        messenger,
        error is BackupException && error.problem == BackupProblem.tooBig
            ? l10n.backupTooBig
            : l10n.backupFailed,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final controller = ref.read(backupControllerProvider);
    final pick = ref.read(backupPickerProvider);
    setState(() => _busy = true);
    var picked = false;
    try {
      Uint8List? file = await pick();
      if (file == null) return;
      picked = true;
      final prepared = await _prepare(controller, file);
      file = null; // the question below need not hold the picked bytes
      if (prepared == null || !mounted) return;
      if (!await _confirm(prepared) || !mounted) return;
      await controller.restore(prepared);
      _say(messenger, l10n.restoreDone);
      router.go('/');
    } catch (error, stack) {
      Logger().error('restore failed', error, stack);
      _say(messenger, switch (error) {
        BackupException(:final problem) => switch (problem) {
          BackupProblem.notBackup => l10n.restoreNotBackup,
          BackupProblem.damaged => l10n.restoreDamaged,
          BackupProblem.tooBig => l10n.restoreTooBig,
          BackupProblem.newer => l10n.restoreNewer,
          BackupProblem.wrongPassphrase ||
          BackupProblem.needsPassphrase => l10n.restoreWrongPassphrase,
        },
        _ => picked ? l10n.restoreFailed : l10n.importOpenFailed,
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Asks for the passphrase if the file needs one; null if the farmer gave up.
  Future<PreparedRestore?> _prepare(
    BackupController controller,
    Uint8List file,
  ) async {
    String? passphrase;
    if (isEncrypted(file)) {
      passphrase = await showDialog<String>(
        context: context,
        builder: (context) => const _PassphraseDialog(),
      );
      if (passphrase == null) return null;
    }
    return controller.prepare(file, passphrase);
  }

  Future<bool> _confirm(PreparedRestore prepared) async {
    final l10n = AppLocalizations.of(context);
    final labels = MaterialLocalizations.of(context);
    final date = labels.formatFullDate(jakartaDate(prepared.createdAt));
    // A phone without data has nothing to lose, so nothing to warn about.
    final replaces = widget.hasData;
    final body = replaces ? l10n.restoreConfirmBody : l10n.restoreFirstBody;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          replaces ? l10n.restoreConfirmTitle : l10n.restoreFirstTitle,
        ),
        content: Text(
          body(prepared.farmName, date, prepared.cohorts, prepared.records),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(labels.cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(replaces ? l10n.restoreReplace : l10n.restoreStart),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = Theme.of(context).textTheme.titleMedium;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.hasData ? l10n.backupTitle : l10n.restoreTitle),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_busy) const LinearProgressIndicator(),
              if (widget.hasData) ...[
                Text(l10n.backupIntro),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.backupProtect),
                  subtitle: Text(l10n.backupProtectHelp),
                  value: _protect,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _protect = value),
                ),
                if (_protect) ...[
                  _PassphraseField(_passphrase, l10n.backupPassphrase),
                  const SizedBox(height: 12),
                  _PassphraseField(_again, l10n.backupPassphraseAgain),
                ],
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : _export,
                  child: Text(l10n.backupCreate),
                ),
                const Divider(height: 48),
                Text(l10n.restoreTitle, style: title),
                const SizedBox(height: 8),
              ],
              Text(l10n.restoreIntro),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _busy ? null : _restore,
                child: Text(l10n.restorePick),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PassphraseField extends StatelessWidget {
  const _PassphraseField(this.controller, this.label, {this.autofocus = false});

  final TextEditingController controller;
  final String label;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    obscureText: true,
    enableSuggestions: false,
    autocorrect: false,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
}

class _PassphraseDialog extends StatefulWidget {
  const _PassphraseDialog();

  @override
  State<_PassphraseDialog> createState() => _PassphraseDialogState();
}

class _PassphraseDialogState extends State<_PassphraseDialog> {
  final _passphrase = TextEditingController();

  @override
  void dispose() {
    _passphrase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.restorePassphraseTitle),
      content: _PassphraseField(
        _passphrase,
        l10n.backupPassphrase,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _passphrase.text),
          child: Text(l10n.restoreOpen),
        ),
      ],
    );
  }
}
