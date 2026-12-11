import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';
import 'screens/home.dart';
import 'screens/ask.dart';
import 'screens/scan.dart';
import 'screens/library.dart';
import 'screens/market.dart';

/// Which tab the shell shows. Other screens can switch tabs through this.
final ValueNotifier<int> currentTab = ValueNotifier<int>(0);

/// A question to send to Rishi when the Ask tab opens (from Home's mic).
final ValueNotifier<bool> startListening = ValueNotifier<bool>(false);

void main() => runApp(const KrushiRatanApp());

class KrushiRatanApp extends StatelessWidget {
  const KrushiRatanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (context, _, _) => MaterialApp(
        title: 'Krushi Ratan',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: const LanguageScreen(),
      ),
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: KR.leafDeep,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                const _Logo(size: 88),
                const SizedBox(height: 20),
                Text(t('appName'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.white)),
                const SizedBox(height: 6),
                Text(t('tagline'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
                const SizedBox(height: 36),
                Text(t('chooseLang'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                const SizedBox(height: 14),
                for (final e in languages.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _LangButton(
                      label: e.value,
                      selected: appLang.value == e.key,
                      onTap: () => appLang.value = e.key,
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: KR.turmeric,
                    foregroundColor: KR.leafDeep,
                    minimumSize: const Size.fromHeight(60),
                  ),
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const Shell()),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(t('start')),
                ),
                const SizedBox(height: 20),
                Text(t('sample'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onPrimary.withValues(alpha: .6), fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LangButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : Colors.white.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? KR.turmeric : Colors.white24, width: selected ? 2 : 1),
          ),
          child: Row(children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: selected ? KR.leafDeep : Colors.white)),
            ),
            Icon(selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? KR.leaf : Colors.white38),
          ]),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final double size;
  const _Logo({required this.size});
  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(color: KR.turmeric, shape: BoxShape.circle),
          child: Icon(Icons.eco_rounded, size: size * .58, color: KR.leafDeep),
        ),
      );
}

class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _pages = <Widget>[HomeScreen(), AskScreen(), ScanScreen(), LibraryScreen(), MarketScreen()];

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, Icons.home_rounded, t('navHome')),
      (Icons.mic_none_rounded, Icons.mic_rounded, t('navAsk')),
      (Icons.center_focus_weak_rounded, Icons.center_focus_strong_rounded, t('navScan')),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, t('navLib')),
      (Icons.storefront_outlined, Icons.storefront_rounded, t('navMarket')),
    ];
    return ValueListenableBuilder<int>(
      valueListenable: currentTab,
      builder: (context, tab, _) {
        final wide = MediaQuery.sizeOf(context).width >= 840;
        final body = IndexedStack(index: tab, children: _pages);
        if (wide) {
          return Scaffold(
            body: Row(children: [
              NavigationRail(
                selectedIndex: tab,
                onDestinationSelected: (i) => currentTab.value = i,
                labelType: NavigationRailLabelType.all,
                leading: const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: _Logo(size: 48)),
                trailing: const Padding(padding: EdgeInsets.only(top: 12), child: LanguageButton()),
                destinations: [
                  for (final it in items)
                    NavigationRailDestination(icon: Icon(it.$1), selectedIcon: Icon(it.$2), label: Text(it.$3)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ]),
          );
        }
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => currentTab.value = i,
            destinations: [
              for (final it in items)
                NavigationDestination(icon: Icon(it.$1), selectedIcon: Icon(it.$2), label: it.$3),
            ],
          ),
        );
      },
    );
  }
}

/// Globe button that opens a sheet to switch language anywhere in the app.
class LanguageButton extends StatelessWidget {
  final Color? color;
  const LanguageButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: t('chooseLang'),
      iconSize: 28,
      color: color,
      icon: const Icon(Icons.translate_rounded),
      onPressed: () => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(t('chooseLang'), style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final e in languages.entries)
                ListTile(
                  minTileHeight: 56,
                  title: Text(e.value, style: const TextStyle(fontSize: 20)),
                  trailing: appLang.value == e.key ? const Icon(Icons.check_circle, color: KR.leaf) : null,
                  onTap: () {
                    appLang.value = e.key;
                    Navigator.pop(ctx);
                  },
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Centres page content and caps its width on large screens.
class PageBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const PageBody({super.key, required this.child, this.maxWidth = 760});
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}
