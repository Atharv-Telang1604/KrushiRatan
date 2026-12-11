import 'package:flutter/material.dart';

import '../l10n.dart';
import '../main.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool taskDone = false;

  static const _days = [
    ({'en': 'Mon', 'mr': 'सोम', 'hi': 'सोम'}, Icons.wb_sunny_rounded, 31),
    ({'en': 'Tue', 'mr': 'मंगळ', 'hi': 'मंगल'}, Icons.wb_sunny_rounded, 32),
    ({'en': 'Wed', 'mr': 'बुध', 'hi': 'बुध'}, Icons.cloud_rounded, 29),
    ({'en': 'Thu', 'mr': 'गुरु', 'hi': 'गुरु'}, Icons.grain_rounded, 26),
    ({'en': 'Fri', 'mr': 'शुक्र', 'hi': 'शुक्र'}, Icons.wb_cloudy_rounded, 28),
  ];

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Container(
          color: KR.leafDeep,
          padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 12, 24),
          child: PageBody(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${t('greeting')}, ${t('farmer')}',
                        style: tt.headlineMedium?.copyWith(color: Colors.white)),
                    Row(children: [
                      const Icon(Icons.place_rounded, size: 16, color: Colors.white70),
                      const SizedBox(width: 4),
                      Flexible(child: Text(t('village'), style: const TextStyle(color: Colors.white70, fontSize: 15))),
                    ]),
                  ]),
                ),
                const LanguageButton(color: Colors.white),
              ]),
              const SizedBox(height: 18),
              _weather(context),
              const SizedBox(height: 16),
              _micCard(context),
            ]),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        sliver: SliverToBoxAdapter(
          child: PageBody(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('whatToDo'), style: tt.titleLarge),
              const SizedBox(height: 12),
              LayoutBuilder(builder: (context, c) {
                const cols = 3;
                final w = (c.maxWidth - (cols - 1) * 12) / cols;
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  _tile(w, Icons.center_focus_strong_rounded, t('tileScan'), const Color(0xFFE8F3E5), KR.leaf, 2),
                  _tile(w, Icons.menu_book_rounded, t('tileLib'), const Color(0xFFFFF3D6), KR.soil, 3),
                  _tile(w, Icons.storefront_rounded, t('tileMarket'), const Color(0xFFFBE6E1), KR.red, 4),
                ]);
              }),
              const SizedBox(height: 24),
              Text(t('todayTask'), style: tt.titleLarge),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: taskDone ? KR.leaf : const Color(0xFFFFF3D6),
                        child: Icon(taskDone ? Icons.check_rounded : Icons.water_drop_rounded,
                            color: taskDone ? Colors.white : KR.soil, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(t('taskText'),
                            style: tt.bodyLarge?.copyWith(
                                decoration: taskDone ? TextDecoration.lineThrough : null,
                                color: taskDone ? cs.onSurfaceVariant : null)),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: taskDone
                          ? TextButton.icon(
                              onPressed: () => setState(() => taskDone = false),
                              icon: const Icon(Icons.undo_rounded),
                              label: Text(t('done')))
                          : FilledButton.icon(
                              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                              onPressed: () => setState(() => taskDone = true),
                              icon: const Icon(Icons.check_rounded),
                              label: Text(t('markDone'))),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              Text(t('myCrops'), style: tt.titleLarge),
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 10, children: [
                _crop(Icons.local_florist_rounded, {'en': 'Tomato · day 45', 'mr': 'टोमॅटो · ४५ वा दिवस', 'hi': 'टमाटर · 45वाँ दिन'}),
                _crop(Icons.spa_rounded, {'en': 'Onion · day 70', 'mr': 'कांदा · ७० वा दिवस', 'hi': 'प्याज़ · 70वाँ दिन'}),
                _crop(Icons.grass_rounded, {'en': 'Soybean · day 20', 'mr': 'सोयाबीन · २० वा दिवस', 'hi': 'सोयाबीन · 20वाँ दिन'}),
              ]),
              const SizedBox(height: 24),
              Text(t('sample'), style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            ]),
          ),
        ),
      ),
    ]);
  }

  Widget _weather(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.wb_sunny_rounded, color: KR.turmeric, size: 44),
          const SizedBox(width: 12),
          const Text('31°', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w700, height: 1)),
          const SizedBox(width: 10),
          Expanded(
            child: Text('${t('today')} · 48% RH',
                style: const TextStyle(color: Colors.white70, fontSize: 15)),
          ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          for (final d in _days)
            Expanded(
              child: Column(children: [
                Text(tr(d.$1), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Icon(d.$2, color: d.$2 == Icons.grain_rounded ? const Color(0xFF8FD3FF) : Colors.white, size: 24),
                Text('${d.$3}°', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ]),
            ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: KR.turmeric, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.warning_amber_rounded, color: KR.leafDeep),
            const SizedBox(width: 8),
            Expanded(
                child: Text(t('weatherAlert'),
                    style: const TextStyle(color: KR.leafDeep, fontWeight: FontWeight.w600, fontSize: 15))),
          ]),
        ),
      ]),
    );
  }

  Widget _micCard(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          startListening.value = true;
          currentTab.value = 1;
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: KR.leaf, shape: BoxShape.circle),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('tapToSpeak'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: KR.leafDeep)),
                Text(t('tapToSpeakSub'), style: const TextStyle(fontSize: 15, color: Color(0xFF4B5B50))),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: KR.leaf, size: 30),
          ]),
        ),
      ),
    );
  }

  Widget _tile(double w, IconData icon, String label, Color bg, Color fg, int tab) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: w,
      child: Material(
        color: dark ? fg.withValues(alpha: .22) : bg,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => currentTab.value = tab,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
            child: Column(children: [
              Icon(icon, size: 40, color: dark ? Colors.white : fg),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.2, color: dark ? Colors.white : fg)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _crop(IconData icon, Map<String, String> label) => Chip(
        avatar: Icon(icon, color: KR.leaf),
        label: Text(tr(label)),
      );
}
