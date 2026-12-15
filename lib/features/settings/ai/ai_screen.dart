// O-06 (T3-02) API key setup: the free-tier privacy notice, the guide, the key
// (pasted, tested, stored, deleted, never shown), the model choice, low-quota
// mode and today's usage. Nothing here is needed by any other screen.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/section_card.dart';
import '../../../app/widgets/screen_header.dart';
import '../../../core/logger.dart';
import '../../../core/result.dart';
import '../../../domain/reasoning/param_edit.dart';
import '../../../l10n/app_localizations.dart';
import '../../../llm/llm_provider.dart';
import '../../record/widgets.dart';
import 'providers.dart';

class AiScreen extends ConsumerWidget {
  const AiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenReady(context, ref.watch(aiStateProvider), _Ai.new);
}

class _Ai extends ConsumerStatefulWidget {
  const _Ai(this.setup);

  final AiState setup;

  @override
  ConsumerState<_Ai> createState() => _AiScreenState();
}

class _AiScreenState extends ConsumerState<_Ai> {
  /// Only ever holds what is being pasted: it starts empty.
  final _key = TextEditingController();
  bool _replacing = false;
  bool _busy = false;
  String? _message;

  /// The live list, once a test has brought it.
  List<LlmModel>? _models;

  AiState get _setup => widget.setup;

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  /// Runs one action with the buttons off; a fault is logged by its type only,
  /// as it may quote the key.
  Future<void> _run(Future<String?> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _message = null;
    });
    String? message;
    try {
      message = await action();
    } catch (error) {
      Logger().error('ai setup: ${error.runtimeType}');
      message = l10n.saveFailed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  Future<void> _test({required bool pasted}) async {
    final l10n = AppLocalizations.of(context);
    if (pasted && _key.text.trim().isEmpty) {
      setState(() => _message = l10n.aiKeyEmpty);
      return;
    }
    final controller = ref.read(aiControllerProvider);
    // The field is emptied as soon as the key is stored.
    void stored() {
      if (!mounted) return;
      _key.clear();
      setState(() => _replacing = false);
    }

    await _run(() async {
      switch (await controller.test(
        pasted: pasted ? _key.text : null,
        onStored: stored,
      )) {
        // Overtaken by a newer test or a delete: nothing to say.
        case null:
          return null;
        case Err(:final error):
          final why = switch (error) {
            LlmFailure.keyRejected => l10n.aiTestKeyRejected,
            LlmFailure.noKey => l10n.aiKeyUnreadable,
            LlmFailure.network => l10n.aiTestOffline,
            LlmFailure.server => l10n.aiTestServer,
            LlmFailure.quota => l10n.aiTestBusy,
            _ => l10n.aiTestFailed,
          };
          return pasted ? '$why ${l10n.aiKeyNotSaved}' : why;
        case Ok(:final value):
          if (mounted) setState(() => _models = value.models);
          return [
            pasted ? l10n.aiKeySaved : l10n.aiTestOk,
            if (value.reverted) l10n.aiModelReverted,
          ].join(' ');
      }
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(aiControllerProvider);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.aiKeyDeleteTitle),
        content: Text(l10n.aiKeyDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.aiKeyDelete),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await _run(() async {
      await controller.deleteKey();
      if (mounted) {
        _key.clear();
        setState(() {
          _replacing = false;
          _models = null;
        });
      }
      return l10n.aiKeyDeleted;
    });
  }

  /// Offers the shipped model and the listed ones that match [pattern] for one of
  /// the two roles; [other] is the ID the other role has, which this one cannot
  /// take.
  Future<void> _pick({
    required String title,
    required String current,
    required String shipped,
    required String other,
    required String? pattern,
    required LlmChoice Function(String id) choose,
  }) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(aiControllerProvider);
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          for (final (id, name, detail) in [
            if (shipped != other) (shipped, l10n.aiModelBuiltIn, shipped),
            for (final m in _models!)
              if (m.id != shipped &&
                  m.id != other &&
                  matchesModelPattern(pattern, m.id))
                (m.id, m.name, m.id),
          ])
            ListTile(
              title: Text(name),
              subtitle: Text(detail),
              selected: id == current,
              onTap: () => Navigator.pop(context, id),
            ),
        ],
      ),
    );
    if (picked == null || picked == current || !mounted) return;
    await _run(() async {
      await controller.save(choose(picked));
      return null;
    });
  }

  String _status(AppLocalizations l10n) {
    final (:hasKey, :params, :mode, shipped: _, usage: _) = _setup;
    if (hasKey == null) return l10n.aiKeyUnreadable;
    if (!hasKey) return l10n.aiStatusNoKey;
    if (mode.model == null) return l10n.aiStatusExhausted;
    if (params.saving) return l10n.aiStatusSaving;
    if (mode.saving) return l10n.aiStatusReduced;
    return l10n.aiStatusReady;
  }

  List<Widget> _keySection(AppLocalizations l10n) {
    final stored = _setup.hasKey == true;
    final entry = !stored || _replacing;
    return [
      if (stored) Text(l10n.aiKeyStored),
      if (entry)
        TextField(
          controller: _key,
          enabled: !_busy,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          autofillHints: null,
          keyboardType: TextInputType.visiblePassword,
          decoration: InputDecoration(labelText: l10n.aiKeyField),
        ),
      Text(l10n.aiTestNote),
      if (entry)
        FilledButton(
          onPressed: _busy ? null : () => _test(pasted: true),
          child: Text(l10n.aiKeyTestAndSave),
        )
      else
        FilledButton(
          onPressed: _busy ? null : () => _test(pasted: false),
          child: Text(l10n.aiKeyTestStored),
        ),
      if (stored && !_replacing)
        OutlinedButton(
          onPressed: _busy ? null : () => setState(() => _replacing = true),
          child: Text(l10n.aiKeyReplace),
        ),
      if (_replacing)
        TextButton(
          onPressed: _busy
              ? null
              : () => setState(() {
                  _key.clear();
                  _replacing = false;
                }),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      // Also offered when storage cannot be read: deleting is the way out.
      if (_setup.hasKey != false)
        TextButton(
          onPressed: _busy ? null : _delete,
          child: Text(l10n.aiKeyDelete),
        ),
      if (_busy) const LinearProgressIndicator(),
      if (_message case final message?)
        Semantics(liveRegion: true, child: Text(message)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (:params, :shipped, :usage, hasKey: _, mode: _) = _setup;
    final listed = _models != null && !_busy;
    Widget model(
      String title,
      String current,
      String shippedId,
      String other,
      String? pattern,
      LlmChoice Function(String id) choose,
    ) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(
        [
          current == shippedId ? l10n.aiModelShipped(current) : current,
          // Only a shipped one can be: a chosen one has been put back.
          if (_models?.any((m) => m.id == current) == false)
            l10n.aiModelNotListed,
        ].join('\n'),
      ),
      trailing: listed ? const Icon(Icons.arrow_drop_down) : null,
      onTap: listed
          ? () => _pick(
              title: title,
              current: current,
              shipped: shippedId,
              other: other,
              pattern: pattern,
              choose: choose,
            )
          : null,
    );

    // The three the app asks, then any other it asked earlier today.
    final ids = {
      params.flashLiteModel,
      params.flashModel,
      params.embeddingModel,
      for (final row in usage) row.model,
    };
    String used(String id) {
      final row = usage.where((r) => r.model == id).firstOrNull;
      final calls = row?.calls ?? 0;
      final budget = id == params.flashLiteModel
          ? params.flashLiteBudget
          : id == params.flashModel
          ? params.flashBudget
          : null;
      return [
        budget == null
            ? l10n.aiUsageCalls(calls)
            : l10n.aiUsageOfBudget(calls, budget),
        if ((row?.errors429 ?? 0) > 0) l10n.aiUsageLimited,
      ].join('\n');
    }

    // What a model is for; one asked earlier today and no longer used has only
    // its name.
    String? use(String id) => id == params.flashLiteModel
        ? l10n.aiUseMain
        : id == params.flashModel
        ? l10n.aiUseFuller
        : id == params.embeddingModel
        ? l10n.aiUseSearch
        : null;

    return Scaffold(
      appBar: ScreenHeader(l10n.aiTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            SectionCard(children: [Text(_status(l10n))]),
            SectionCard(
              title: l10n.aiPrivacyTitle,
              children: [
                SelectableText(l10n.aiPrivacyBody),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(l10n.aiGuideTitle),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [SelectableText(l10n.aiGuideSteps)],
                ),
              ],
            ),
            SectionCard(title: l10n.aiKeyTitle, children: _keySection(l10n)),
            SectionCard(
              title: l10n.aiModelsTitle,
              children: [
                if (_models == null) Text(l10n.aiModelsNeedList),
                model(
                  l10n.aiModelMain,
                  params.flashLiteModel,
                  shipped.flashLite,
                  params.flashModel,
                  params.flashLitePattern,
                  (id) => (
                    flashLite: id,
                    flash: params.flashModel,
                    saving: params.saving,
                  ),
                ),
                model(
                  l10n.aiModelFuller,
                  params.flashModel,
                  shipped.flash,
                  params.flashLiteModel,
                  params.flashPattern,
                  (id) => (
                    flashLite: params.flashLiteModel,
                    flash: id,
                    saving: params.saving,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.aiSaving),
                  subtitle: Text(l10n.aiSavingHelp),
                  value: params.saving,
                  onChanged: _busy
                      ? null
                      : (on) => _run(() async {
                          await ref.read(aiControllerProvider).save((
                            flashLite: params.flashLiteModel,
                            flash: params.flashModel,
                            saving: on,
                          ));
                          return null;
                        }),
                ),
              ],
            ),
            SectionCard(
              title: l10n.aiUsageTitle,
              children: [
                for (final id in ids)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(use(id) ?? id),
                    subtitle: Text(
                      [if (use(id) != null) id, used(id)].join('\n'),
                    ),
                  ),
                Text(l10n.aiUsageReset),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
