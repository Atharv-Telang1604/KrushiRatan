import 'package:flutter/material.dart';

import '../data.dart';
import '../l10n.dart';
import '../main.dart';
import '../theme.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';
  String? _cat;
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<Practice> get _filtered {
    final q = _query.toLowerCase().trim();
    return practices.where((p) {
      if (_cat != null && p.category != _cat) return false;
      if (q.isEmpty) return true;
      final hay = [
        ...p.name.values,
        ...p.summary.values,
        ...p.crops,
        ...p.targets,
        p.source,
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      appBar: AppBar(title: Text(t('libTitle')), actions: const [LanguageButton(), SizedBox(width: 8)]),
      body: PageBody(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _ctrl,
              style: const TextStyle(fontSize: 17),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: t('search'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() {
                          _ctrl.clear();
                          _query = '';
                        }),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(t('all')),
                    selected: _cat == null,
                    onSelected: (_) => setState(() => _cat = null),
                  ),
                ),
                for (final e in categories.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tr(e.value)),
                      selected: _cat == e.key,
                      onSelected: (_) => setState(() => _cat = _cat == e.key ? null : e.key),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.search_off_rounded, size: 56),
                        const SizedBox(height: 12),
                        Text(t('noResults'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => currentTab.value = 1,
                          icon: const Icon(Icons.mic_rounded),
                          label: Text(t('tileAsk')),
                        ),
                      ]),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _card(list[i]),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _card(Practice p) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PracticeDetail(practice: p))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: KR.sprout, borderRadius: BorderRadius.circular(14)),
              child: Icon(p.icon, color: KR.leaf, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr(p.name), style: tt.titleLarge?.copyWith(fontSize: 20)),
                Text(tr(p.summary), style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  _tag(tr(categories[p.category]!), KR.soil),
                  _tag(p.cost, KR.leaf),
                  if (p.reviewed) _tag(t('reviewed'), const Color(0xFF2E7D6B), icon: Icons.verified_rounded),
                ]),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded),
          ]),
        ),
      ),
    );
  }
}

Widget _tag(String text, Color c, {IconData? icon}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 14, color: c), const SizedBox(width: 4)],
        Text(text, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    );

class PracticeDetail extends StatelessWidget {
  final Practice practice;
  const PracticeDetail({super.key, required this.practice});

  @override
  Widget build(BuildContext context) {
    final p = practice;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    Widget section(String title, IconData icon, Widget child) => Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, color: KR.leaf),
              const SizedBox(width: 8),
              Text(title, style: tt.titleLarge),
            ]),
            const SizedBox(height: 8),
            child,
          ]),
        );
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 210,
          backgroundColor: KR.leafDeep,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: t('listen'),
              icon: const Icon(Icons.volume_up_rounded),
              onPressed: () =>
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('voiceSoon')))),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsetsDirectional.only(start: 56, bottom: 14, end: 16),
            title: Text(tr(p.name),
                style: tt.titleLarge?.copyWith(color: Colors.white, fontSize: 22)),
            background: Stack(fit: StackFit.expand, children: [
              Positioned(
                right: -20,
                bottom: -30,
                child: Icon(p.icon, size: 220, color: Colors.white.withValues(alpha: .1)),
              ),
              Positioned(
                left: 20,
                right: 20,
                top: 90,
                child: Text(tr(p.summary),
                    maxLines: 2,
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: PageBody(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 8, runSpacing: 6, children: [
                  _tag(tr(categories[p.category]!), KR.soil),
                  _tag('${t('cost')}: ${p.cost}', KR.leaf),
                  p.reviewed
                      ? _tag(t('reviewed'), const Color(0xFF2E7D6B), icon: Icons.verified_rounded)
                      : _tag(t('pendingReview'), const Color(0xFFB26A00), icon: Icons.hourglass_top_rounded),
                ]),
                section(
                  t('ingredients'),
                  Icons.inventory_2_outlined,
                  Card(
                    child: Column(children: [
                      for (final ing in p.ingredients)
                        ListTile(
                          leading: const Icon(Icons.check_circle_outline_rounded, color: KR.leaf),
                          title: Text(tr(ing), style: const TextStyle(fontSize: 17)),
                        ),
                    ]),
                  ),
                ),
                section(
                  t('steps'),
                  Icons.format_list_numbered_rounded,
                  Column(children: [
                    for (var i = 0; i < p.steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: KR.turmeric,
                            child: Text('${i + 1}',
                                style: const TextStyle(color: KR.leafDeep, fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(tr(p.steps[i]), style: tt.bodyLarge)),
                        ]),
                      ),
                  ]),
                ),
                section(t('use'), Icons.agriculture_rounded, Text(tr(p.use), style: tt.bodyLarge)),
                section(
                  t('safety'),
                  Icons.health_and_safety_outlined,
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3D6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(tr(p.safety),
                        style: const TextStyle(fontSize: 17, color: Color(0xFF5A3B00), height: 1.4)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('${t('source')}: ${p.source} · ${p.id}',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(t('sample'), style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
