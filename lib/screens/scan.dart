import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data.dart';
import '../l10n.dart';
import '../main.dart';
import '../theme.dart';
import 'library.dart';

enum _Stage { pick, analysing, result }

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  _Stage _stage = _Stage.pick;
  Uint8List? _photo;
  Diagnosis? _dx;
  int _sampleIndex = 0;

  Future<void> _pickPhoto() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600);
      if (f == null) return;
      final bytes = await f.readAsBytes();
      // Demo: pick a result from the photo's size. Production calls the
      // vision model (on-device TFLite first, server model as second opinion).
      _analyse(diagnoses[bytes.length % diagnoses.length], bytes);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the photo.')));
      }
    }
  }

  Future<void> _analyse(Diagnosis dx, Uint8List? bytes) async {
    setState(() {
      _photo = bytes;
      _sampleIndex = diagnoses.indexOf(dx);
      _stage = _Stage.analysing;
    });
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() {
      _dx = dx;
      _stage = _Stage.result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('scanTitle')), actions: const [LanguageButton(), SizedBox(width: 8)]),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch (_stage) {
          _Stage.pick => _pickView(context),
          _Stage.analysing => _analysingView(context),
          _Stage.result => _resultView(context),
        },
      ),
    );
  }

  Widget _leafArt(int i, {double size = 120}) {
    final d = diagnoses[i];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: const Color(0xFFE8F3E5), borderRadius: BorderRadius.circular(16)),
      child: Stack(alignment: Alignment.center, children: [
        Icon(Icons.eco_rounded, size: size * .8, color: const Color(0xFF4E9A44)),
        for (final o in const [Offset(-.18, -.05), Offset(.1, .12), Offset(.05, -.2)])
          Align(
            alignment: Alignment(o.dx * 2.2, o.dy * 2.2),
            child: Container(
              width: size * .11,
              height: size * .11,
              decoration: BoxDecoration(
                color: d.tone,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.brown.shade800, width: 1.5),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _pickView(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      key: const ValueKey('pick'),
      padding: const EdgeInsets.all(16),
      child: PageBody(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: 260,
            decoration: BoxDecoration(
              color: KR.leafDeep,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(alignment: Alignment.center, children: [
              Icon(Icons.eco_rounded, size: 150, color: Colors.white.withValues(alpha: .12)),
              for (final a in const [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight])
                Align(
                  alignment: a,
                  child: Padding(
                    padding: const EdgeInsets.all(36),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        border: Border(
                          top: a.y < 0 ? const BorderSide(color: KR.turmeric, width: 4) : BorderSide.none,
                          bottom: a.y > 0 ? const BorderSide(color: KR.turmeric, width: 4) : BorderSide.none,
                          left: a.x < 0 ? const BorderSide(color: KR.turmeric, width: 4) : BorderSide.none,
                          right: a.x > 0 ? const BorderSide(color: KR.turmeric, width: 4) : BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Text(t('scanSub'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
            onPressed: _pickPhoto,
            icon: const Icon(Icons.photo_camera_rounded, size: 28),
            label: Text(t('takePhoto')),
          ),
          const SizedBox(height: 24),
          Text(t('orTry'), style: tt.titleMedium),
          const SizedBox(height: 10),
          Row(children: [
            for (var i = 0; i < diagnoses.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _analyse(diagnoses[i], null),
                  child: LayoutBuilder(
                    builder: (context, c) => Column(children: [
                      _leafArt(i, size: c.maxWidth.clamp(80, 140).toDouble()),
                      const SizedBox(height: 6),
                      Text(tr(diagnoses[i].crop), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 20),
          Text(t('sample'), style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Widget _analysingView(BuildContext context) {
    return Center(
      key: const ValueKey('analysing'),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: _photo != null
              ? Image.memory(_photo!, width: 220, height: 220, fit: BoxFit.cover)
              : _leafArt(_sampleIndex, size: 220),
        ),
        const SizedBox(height: 24),
        const SizedBox(width: 220, child: LinearProgressIndicator(minHeight: 6)),
        const SizedBox(height: 12),
        Text(t('analysing'), style: Theme.of(context).textTheme.titleLarge),
      ]),
    );
  }

  Widget _resultView(BuildContext context) {
    final dx = _dx!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final p = practiceById(dx.practiceId);
    return SingleChildScrollView(
      key: const ValueKey('result'),
      padding: const EdgeInsets.all(16),
      child: PageBody(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _photo != null
                      ? Image.memory(_photo!, width: 104, height: 104, fit: BoxFit.cover)
                      : _leafArt(_sampleIndex, size: 104),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr(dx.crop), style: tt.titleMedium?.copyWith(color: cs.onSurfaceVariant)),
                    Text(tr(dx.disease), style: tt.headlineSmall),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      _pill('${t('severity')}: ${tr(dx.severity)}', dx.tone),
                      _pill('${t('confidence')}: ${(dx.confidence * 100).round()}%', KR.leaf),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Text(tr(dx.cause), style: tt.bodyLarge),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: dx.confidence, minHeight: 8, color: KR.leaf),
          ),
          const SizedBox(height: 20),
          Text(t('whatToDoNow'), style: tt.titleLarge),
          const SizedBox(height: 8),
          for (var i = 0; i < dx.actions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: KR.turmeric,
                  child: Text('${i + 1}', style: const TextStyle(color: KR.leafDeep, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(tr(dx.actions[i]), style: tt.bodyLarge)),
              ]),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => PracticeDetail(practice: p))),
            icon: Icon(p.icon),
            label: Text('${t('openRemedy')}: ${tr(p.name)}'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _stage = _Stage.pick;
              _photo = null;
            }),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(t('scanAgain')),
          ),
          const SizedBox(height: 16),
          Text(t('sample'), style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Widget _pill(String text, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 14)),
      );
}
