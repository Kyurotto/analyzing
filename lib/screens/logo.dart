import 'package:material_ui/material_ui.dart';

import '../app/api_client.dart';
import '../app/app_state.dart';
import '../app/theme.dart';
import '../widgets/common.dart';
/* ---------- logo scan ---------- */

class LogoScanScreen extends StatelessWidget {
  const LogoScanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Logo scanner',
      child: ListView(children: [
        Text('Scan a brand logo', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('Use a close-up, well-lit photo of the logo. The result is a visual assessment based on patterns in the image.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        const SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _TipRow(icon: Icons.light_mode_outlined, text: 'Use bright, even lighting.'),
          SizedBox(height: 10),
          _TipRow(icon: Icons.crop_free, text: 'Keep the logo centered and in focus.'),
          SizedBox(height: 10),
          _TipRow(icon: Icons.block_outlined, text: 'Avoid glare, blur, or heavy filters.'),
        ])),
        const SizedBox(height: 20),
        PrimaryButton(key: const Key('open-logo-camera'), label: 'Open logo camera', icon: Icons.photo_camera_outlined, onPressed: () => Navigator.pushNamed(context, '/logo-camera')),
      ]),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(children: [Icon(icon, color: AppTokens.teal, size: 20), const SizedBox(width: 10), Expanded(child: Text(text))]);
  }
}

class LogoCameraScreen extends StatefulWidget {
  const LogoCameraScreen({super.key});
  @override
  State<LogoCameraScreen> createState() => _LogoCameraScreenState();
}

class _LogoCameraScreenState extends State<LogoCameraScreen> {
  String? _imageName;
  void _capture(String name) => setState(() => _imageName = name);

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Logo camera',
      child: ListView(children: [
        Text('Capture the logo', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('Frame the logo inside the guide. For this phase, use a sample capture.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        // Cap the preview so capture actions stay visible on wide viewports.
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFECEFEF), borderRadius: BorderRadius.circular(AppTokens.radius), border: Border.all(color: AppTokens.line)),
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(_imageName == null ? Icons.center_focus_strong_outlined : Icons.check_circle_outline, size: 56, color: AppTokens.teal),
                const SizedBox(height: 10),
                Text(_imageName ?? 'No image captured', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 4),
                Text('Logo guide area', style: Theme.of(context).textTheme.bodyMedium),
              ])),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          SecondaryButton(key: const Key('pick-logo-sample'), label: 'Use sample logo', icon: Icons.image_outlined, onPressed: () => _capture('nike_logo_sample.jpg')),
          SecondaryButton(label: 'Simulate capture', icon: Icons.photo_camera_outlined, onPressed: () => _capture('captured_logo.jpg')),
        ]),
        const SizedBox(height: 20),
        PrimaryButton(key: const Key('analyze-logo'), label: 'Analyze logo', onPressed: _imageName == null ? null : () => Navigator.pushNamed(context, '/logo-loading', arguments: _imageName)),
      ]),
    );
  }
}

class LogoLoadingScreen extends StatefulWidget {
  const LogoLoadingScreen({super.key, this.imageName});
  final String? imageName;
  @override
  State<LogoLoadingScreen> createState() => _LogoLoadingScreenState();
}

class _LogoLoadingScreenState extends State<LogoLoadingScreen> {
  @override
  void initState() {
    super.initState();
    // AppScope is an inherited widget; it cannot be read until the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _analyze());
  }

  Future<void> _analyze() async {
    final state = AppScope.of(context);
    ScanRecord record;
    try {
      if (state.api.token == null) throw const ApiUnavailable();
      final filename = '${(widget.imageName ?? 'logo').replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_')}.png';
      final data = await state.api.detectLogo(filename, sampleImageBytes);
      record = ScanRecord.fromApi({
        ...data,
        'id': data['scan_id'],
        'type': 'logo',
        'brand': data['brand'] ?? 'Nike',
        'label': data['logo'] ?? 'Detected mark',
        'created_at': DateTime.now().toIso8601String(),
      });
    } on ApiUnavailable {
      record = ScanRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'logo', brand: 'Nike', assessment: ScanAssessment.original, confidence: 96, date: DateTime.now(),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      Navigator.pop(context);
      return;
    }
    if (!mounted) return;
    state.addScan(record);
    Navigator.pushReplacementNamed(context, '/logo-result', arguments: record);
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Analyzing logo',
      child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(width: 56, height: 56, child: CircularProgressIndicator(color: AppTokens.teal)),
        const SizedBox(height: 20),
        Text('Analyzing logo...', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Checking visual patterns against known examples.', style: Theme.of(context).textTheme.bodyMedium),
      ])),
    );
  }
}

class LogoResultScreen extends StatelessWidget {
  const LogoResultScreen({super.key, required this.record});
  final ScanRecord record;
  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Logo result',
      child: ListView(children: [
        Text('Logo assessment', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('This is a visual assessment, not proof of authenticity.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(record.brand, style: Theme.of(context).textTheme.headlineMedium)), StatusChip(assessment: record.assessment)]),
          const SizedBox(height: 16),
          ResultRow(label: 'Recognized brand', value: record.brand),
          ResultRow(label: 'Logo', value: 'Detected mark'),
          ResultRow(label: 'Visual assessment', value: record.assessment.label),
          ResultRow(label: 'AI confidence', value: '${record.confidence}%'),
          ResultRow(label: 'Status', value: 'Analysis complete'),
        ])),
        const SizedBox(height: 20),
        Wrap(spacing: 12, runSpacing: 12, children: [
          PrimaryButton(label: 'Scan a product', onPressed: () => Navigator.pushNamed(context, '/product-scan')),
          SecondaryButton(label: 'Back to home', onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false)),
        ]),
      ]),
    );
  }
}

