import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data.dart';
import '../l10n.dart';
import '../main.dart';
import '../theme.dart';

String _inr(int v) {
  final s = v.toString();
  if (s.length <= 3) return '₹$s';
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(t('marketTitle')), actions: const [LanguageButton(), SizedBox(width: 8)]),
      body: PageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(t('marketSub'), style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 12),
            for (final m in mandi) ...[_MandiCard(item: m), const SizedBox(height: 10)],
            const SizedBox(height: 8),
            Text(t('sample'), style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _MandiCard extends StatelessWidget {
  final MandiItem item;
  const _MandiCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final first = item.prices.first, last = item.prices.last;
    final change = (last - first) / first * 100;
    final up = change >= 0;
    final trendColor = up ? KR.leaf : KR.red;
    final (adviceText, adviceColor, adviceIcon) = switch (item.advice) {
      'sell' => (t('sell'), KR.leaf, Icons.sell_rounded),
      'hold' => (t('hold'), KR.red, Icons.pause_circle_rounded),
      _ => (t('watch'), const Color(0xFFB26A00), Icons.visibility_rounded),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr(item.crop), style: tt.titleLarge?.copyWith(fontSize: 21)),
                Text(item.market, style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(_inr(last), style: tt.headlineSmall),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(up ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: trendColor, size: 20),
                const SizedBox(width: 4),
                Text('${up ? '+' : ''}${change.toStringAsFixed(1)}%',
                    style: TextStyle(color: trendColor, fontWeight: FontWeight.w700)),
              ]),
            ]),
          ]),
          const SizedBox(height: 10),
          SizedBox(
            height: 56,
            width: double.infinity,
            child: CustomPaint(painter: _Spark(item.prices, trendColor, cs.outlineVariant)),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: adviceColor.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(adviceIcon, color: adviceColor),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(adviceText, style: TextStyle(color: adviceColor, fontWeight: FontWeight.w700, fontSize: 16)),
                  Text(tr(item.reason), style: const TextStyle(fontSize: 15)),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Spark extends CustomPainter {
  final List<int> v;
  final Color c;
  final Color grid;
  _Spark(this.v, this.c, this.grid);

  @override
  void paint(Canvas canvas, Size s) {
    final lo = v.reduce(math.min).toDouble(), hi = v.reduce(math.max).toDouble();
    final span = (hi - lo) == 0 ? 1 : hi - lo;
    Offset pt(int i) => Offset(i / (v.length - 1) * (s.width - 8) + 4, 6 + (1 - (v[i] - lo) / span) * (s.height - 12));
    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 1; i < v.length; i++) {
      path.lineTo(pt(i).dx, pt(i).dy);
    }
    final fill = Path.from(path)
      ..lineTo(pt(v.length - 1).dx, s.height)
      ..lineTo(pt(0).dx, s.height)
      ..close();
    canvas.drawLine(Offset(0, s.height - .5), Offset(s.width, s.height - .5), Paint()..color = grid);
    canvas.drawPath(fill, Paint()..color = c.withValues(alpha: .12));
    canvas.drawPath(
        path,
        Paint()
          ..color = c
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round);
    canvas.drawCircle(pt(v.length - 1), 4.5, Paint()..color = c);
  }

  @override
  bool shouldRepaint(covariant _Spark old) => old.v != v || old.c != c;
}
