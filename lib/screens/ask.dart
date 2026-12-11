import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';
import '../l10n.dart';
import '../main.dart';
import '../theme.dart';
import 'library.dart';

class _Msg {
  final bool fromUser;
  final String text;
  final String? practiceId;
  _Msg(this.fromUser, this.text, [this.practiceId]);
}

class AskScreen extends StatefulWidget {
  const AskScreen({super.key});
  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> with SingleTickerProviderStateMixin {
  final _msgs = <_Msg>[];
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _listening = false;
  bool _thinking = false;
  int _demoQ = 0;
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    startListening.addListener(_onStartListening);
  }

  void _onStartListening() {
    if (startListening.value) {
      startListening.value = false;
      _listen();
    }
  }

  @override
  void dispose() {
    startListening.removeListener(_onStartListening);
    _pulse.dispose();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Demo of voice input: shows the listening state, then "transcribes" a
  /// sample question. In production audio goes to BHASHINI ASR.
  Future<void> _listen() async {
    if (_listening || _thinking) return;
    setState(() => _listening = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    final q = tr(suggestions[_demoQ % suggestions.length]);
    _demoQ++;
    setState(() => _listening = false);
    _send(q);
  }

  Future<void> _send(String text) async {
    text = text.trim();
    if (text.isEmpty || _thinking) return;
    _ctrl.clear();
    setState(() {
      _msgs.add(_Msg(true, text));
      _thinking = true;
    });
    _toBottom();
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    final lower = text.toLowerCase();
    Answer? hit;
    for (final a in answers) {
      if (a.keywords.any((k) => lower.contains(k.toLowerCase()))) {
        hit = a;
        break;
      }
    }
    setState(() {
      _thinking = false;
      _msgs.add(_Msg(false, hit != null ? tr(hit.text) : tr(fallbackAnswer), hit?.practiceId));
    });
    _toBottom();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent + 200,
              duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const CircleAvatar(backgroundColor: KR.turmeric, child: Icon(Icons.self_improvement_rounded, color: KR.leafDeep)),
          const SizedBox(width: 10),
          Text(t('askTitle')),
        ]),
        actions: const [LanguageButton(), SizedBox(width: 8)],
      ),
      body: PageBody(
        child: Column(children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                _bubble(_Msg(false, t('askWelcome'))),
                if (_msgs.isEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final s in suggestions)
                      ActionChip(
                        avatar: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                        label: Text(tr(s)),
                        onPressed: () => _send(tr(s)),
                      ),
                  ]),
                ],
                for (final m in _msgs) _bubble(m),
                if (_thinking)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(children: [
                      const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: 10),
                      Text(t('thinking'), style: TextStyle(color: cs.onSurfaceVariant)),
                    ]),
                  ),
              ],
            ),
          ),
          _inputBar(context),
        ]),
      ),
    );
  }

  Widget _bubble(_Msg m) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final p = m.practiceId == null ? null : practiceById(m.practiceId!);
    return Align(
      alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: m.fromUser ? KR.leaf : (dark ? const Color(0xFF1A261D) : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(m.fromUser ? 18 : 4),
            bottomRight: Radius.circular(m.fromUser ? 4 : 18),
          ),
          border: m.fromUser ? null : Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m.text,
              style: TextStyle(fontSize: 17, height: 1.45, color: m.fromUser ? Colors.white : cs.onSurface)),
          if (!m.fromUser) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(44, 40)),
                onPressed: () => ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(t('voiceSoon')))),
                icon: const Icon(Icons.volume_up_rounded, size: 20),
                label: Text(t('listen')),
              ),
              if (p != null)
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size(44, 40)),
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => PracticeDetail(practice: p))),
                  icon: Icon(p.icon, size: 20),
                  label: Text('${t('source')}: ${tr(p.name)}'),
                ),
            ]),
          ],
        ]),
      ),
    );
  }

  Widget _inputBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: .5))),
        ),
        child: _listening
            ? Row(children: [
                Expanded(
                  child: Text(t('listening'),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: KR.leaf)),
                ),
                _micButton(),
              ])
            : Row(children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: const TextStyle(fontSize: 17),
                    textInputAction: TextInputAction.send,
                    onSubmitted: _send,
                    decoration: InputDecoration(
                      hintText: t('askHint'),
                      suffixIcon: IconButton(
                        tooltip: 'Send',
                        icon: const Icon(Icons.send_rounded),
                        onPressed: () => _send(_ctrl.text),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _micButton(),
              ]),
      ),
    );
  }

  Widget _micButton() {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: _listening
              ? [BoxShadow(color: KR.leaf.withValues(alpha: .35), blurRadius: 0, spreadRadius: 4 + 10 * _pulse.value)]
              : null,
        ),
        child: child,
      ),
      child: Material(
        color: _listening ? KR.red : KR.leaf,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _listen,
          child: SizedBox(
            width: 64,
            height: 64,
            child: Icon(_listening ? Icons.graphic_eq_rounded : Icons.mic_rounded, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
