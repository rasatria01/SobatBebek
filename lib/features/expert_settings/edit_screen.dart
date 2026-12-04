// K-03 expert settings (T2-09): one group of numbers is edited as a draft, then
// shown old and new with the K1 scenario suite before it becomes a version.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
import '../../data/database.dart';
import '../../data/params/param_content.dart';
import '../../data/params/param_store.dart';
import '../../domain/reasoning/param_edit.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';
import 'expert_screen.dart';
import 'labels.dart';
import 'providers.dart';

class ExpertEditScreen extends ConsumerWidget {
  const ExpertEditScreen(this.kind, {super.key});

  final ParamKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(kindFormProvider(kind)),
    // A new active version starts a new draft.
    (form) => _Editor(kind, form, key: ValueKey(form.active.id)),
  );
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor(this.kind, this.form, {super.key});

  final ParamKind kind;
  final KindForm form;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final _active = valuesOf(widget.form.active);
  late final _shipped = valuesOf(widget.form.shipped);
  late final _draft = {..._active};

  bool get _changed => valueChanges(_active, _draft).isNotEmpty;

  Future<void> _edit(String path, ValueField field) async {
    final value = await showDialog<num>(
      context: context,
      builder: (_) => _ValueDialog(
        widget.kind,
        widget.form.shipped,
        path,
        field,
        _draft[path]!,
      ),
    );
    if (value != null && mounted) setState(() => _draft[path] = value);
  }

  Future<void> _check() async {
    // Held on to: the new version may replace this editor before the answer.
    final navigator = Navigator.of(context);
    final applied = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => _PreviewScreen(widget.form.shipped, (
          kind: widget.kind,
          from: widget.form.active.id,
          values: {..._draft},
        )),
      ),
    );
    if (applied == true && navigator.mounted) navigator.pop();
  }

  Future<void> _useShipped() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.expertUseShipped),
        content: Text(
          [
            l10n.expertUseShippedConfirm,
            if (_changed) l10n.expertUseShippedDiscard,
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final controller = ref.read(expertControllerProvider);
    await trySave(context, () => controller.useShipped(widget.kind));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final edited = widget.form.active.changedBy == userAuthor;
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          [
            versionText(l10n, edited, widget.form.active.version),
            if (widget.form.setAside) l10n.expertSetAside,
            switch (widget.kind) {
              ParamKind.bn => l10n.expertCausesNote,
              ParamKind.utility => l10n.expertActionsNote,
              _ => l10n.expertLimitsNote,
            },
          ].join('\n\n'),
        ),
      ),
      if (edited)
        ListTile(
          leading: const Icon(Icons.restore),
          title: Text(l10n.expertUseShipped),
          onTap: _useShipped,
        ),
    ];
    String? section;
    for (final MapEntry(key: path, :value) in _draft.entries) {
      final field = valueField(
        l10n,
        widget.kind,
        path,
        ages: ageLimitsOf(widget.form.active),
      );
      if (field.section != section) {
        section = field.section;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text(section, style: Theme.of(context).textTheme.titleSmall),
          ),
        );
      }
      final shipped = _shipped[path];
      children.add(
        ListTile(
          title: Text(field.label),
          subtitle: Text(
            [
              valueText(l10n, field, value),
              if (value != shipped)
                l10n.expertShippedValue(valueText(l10n, field, shipped)),
              if (value != _active[path]) l10n.expertUnsaved,
            ].join(' · '),
          ),
          trailing: const Icon(Icons.edit),
          onTap: () => _edit(path, field),
        ),
      );
    }
    final screen = Scaffold(
      appBar: AppBar(title: Text(kindTitle(l10n, widget.kind))),
      // Built whole: a few dozen rows.
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _changed ? _check : null,
            child: Text(l10n.expertCheck),
          ),
        ),
      ),
    );
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDiscard(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: screen,
    );
  }
}

/// Pops the stored value of what was typed; nothing on cancel.
class _ValueDialog extends StatefulWidget {
  const _ValueDialog(
    this.kind,
    this.shipped,
    this.path,
    this.field,
    this.value,
  );

  final ParamKind kind;
  final ParamSet shipped;
  final String path;
  final ValueField field;
  final num value;

  @override
  State<_ValueDialog> createState() => _ValueDialogState();
}

class _ValueDialogState extends State<_ValueDialog> {
  late final _shown = inputText(widget.field, widget.value);
  late final _text = TextEditingController(text: _shown);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final l10n = AppLocalizations.of(context);
    // Left as shown: the stored value, which may have more decimals, stays.
    if (_text.text == _shown) {
      Navigator.pop(context);
      return;
    }
    final value = typedValue(widget.field, _text.text);
    if (value == null) {
      setState(() => _error = l10n.expertNotNumber);
      return;
    }
    try {
      editedJson(
        widget.kind,
        jsonDecode(widget.shipped.json) as Map<String, dynamic>,
        {widget.path: value},
        userVersionBase + 1,
      );
    } on FormatException {
      setState(() => _error = l10n.expertOnlyEarlier);
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = MaterialLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.field.label),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.field.section),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: widget.field.scale == 100
                  ? l10n.expertPercentField
                  : l10n.expertNumberField,
              errorText: _error,
              errorMaxLines: 4,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(labels.cancelButtonLabel),
        ),
        FilledButton(onPressed: _done, child: Text(labels.okButtonLabel)),
      ],
    );
  }
}

/// The waspada limit, which the turun limit must stay above.
String _watchPoints(ParamSet thresholds) {
  final content = parseParams(
    thresholds.kind,
    thresholds.version,
    thresholds.json,
  ) as ThresholdsContent;
  return NumberFormat('0.###', 'id').format(content.curve.waspadaPoints);
}

/// Pops true once the draft is the active version.
class _PreviewScreen extends ConsumerStatefulWidget {
  const _PreviewScreen(this.shipped, this.draft);

  final ParamSet shipped;
  final Draft draft;

  @override
  ConsumerState<_PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<_PreviewScreen> {
  late final Future<Preview?> _preview = _load();
  bool _saving = false;

  Future<Preview?> _load() async {
    try {
      return await ref.read(expertControllerProvider).preview(widget.draft);
    } catch (error, stack) {
      Logger().error('edit not checked', error, stack);
      rethrow;
    }
  }

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(expertControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final saved = await trySave(context, () => controller.apply(widget.draft));
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.expertApplied)));
    Navigator.of(context).pop(true);
  }

  String _invalid(AppLocalizations l10n) => [
    l10n.expertInvalid,
    if (widget.draft.kind == ParamKind.thresholds)
      l10n.expertInvalidWatch(_watchPoints(widget.shipped)),
  ].join(' ');

  List<Widget> _suite(AppLocalizations l10n, Preview preview) {
    final now = preview.current, then = preview.edited;
    final theme = Theme.of(context);
    return [
      Text(l10n.expertSuiteTitle, style: theme.textTheme.titleMedium),
      Text(l10n.expertSuiteAbout(then.total, then.drafts)),
      for (final line in [
        if (widget.draft.kind != ParamKind.bn) l10n.expertSuiteUnaffected,
        l10n.expertSuiteTop1(now.top1, then.top1, then.total),
        l10n.expertSuiteTop2(now.top2, then.top2, then.total),
        l10n.expertSuiteGate(now.gateMisses, then.gateMisses),
      ])
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(line)),
      if (then.top1 < now.top1 ||
          then.top2 < now.top2 ||
          then.gateMisses > now.gateMisses)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.expertSuiteWorse,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder(
      future: _preview,
      builder: (context, snapshot) {
        final preview = snapshot.data;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.expertPreviewTitle)),
          body: snapshot.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (snapshot.hasError)
                        Text(l10n.expertNotChecked)
                      else if (preview == null)
                        Text(_invalid(l10n))
                      else ...[
                        ..._suite(l10n, preview),
                        const Divider(height: 32),
                        ValueChangeList(widget.shipped, preview.changes),
                        const SizedBox(height: 16),
                        Text(l10n.expertOpenCases),
                      ],
                    ],
                  ),
                ),
          bottomNavigationBar: preview == null
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FilledButton(
                      onPressed: _saving ? null : _apply,
                      child: Text(l10n.expertApply),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
