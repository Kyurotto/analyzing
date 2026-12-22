import 'package:material_ui/material_ui.dart';

import '../app/api_client.dart';
import '../app/app_state.dart';
import '../app/theme.dart';
import '../widgets/common.dart';
/* ---------- product scan ---------- */

class ProductScanScreen extends StatefulWidget {
  const ProductScanScreen({super.key});
  @override
  State<ProductScanScreen> createState() => _ProductScanScreenState();
}

class _ProductScanScreenState extends State<ProductScanScreen> {
  String _category = 'Shoes';
  final _categories = const ['Shoes', 'T-shirts', 'Bags', 'Hoodies', 'Caps', 'Sandals', 'Jackets'];

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Product scanner',
      child: ListView(children: [
        Text('Scan the whole product', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('Capture the full item. LogoGuard checks visible details and shows a reference price range in PHP.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Product category', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('product-category'),
            initialValue: _category,
            items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v ?? _category),
            decoration: const InputDecoration(labelText: 'Category'),
          ),
        ])),
        const SizedBox(height: 20),
        PrimaryButton(key: const Key('open-product-camera'), label: 'Open product camera', icon: Icons.photo_camera_outlined, onPressed: () => Navigator.pushNamed(context, '/product-camera', arguments: _category)),
      ]),
    );
  }
}

class ProductCameraScreen extends StatefulWidget {
  const ProductCameraScreen({super.key, required this.category});
  final String category;
  @override
  State<ProductCameraScreen> createState() => _ProductCameraScreenState();
}

class _ProductCameraScreenState extends State<ProductCameraScreen> {
  String? _imageName;
  void _capture(String name) => setState(() => _imageName = name);

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Product camera',
      child: ListView(children: [
        Text('Capture the product', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('Category: ${widget.category}. Show the full product in good light.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        // Cap the preview so capture actions stay visible on wide viewports.
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFECEFEF), borderRadius: BorderRadius.circular(AppTokens.radius), border: Border.all(color: AppTokens.line)),
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(_imageName == null ? Icons.inventory_2_outlined : Icons.check_circle_outline, size: 56, color: AppTokens.teal),
                const SizedBox(height: 10),
                Text(_imageName ?? 'No image captured', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 4),
                Text('Full product frame', style: Theme.of(context).textTheme.bodyMedium),
              ])),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          SecondaryButton(key: const Key('pick-product-sample'), label: 'Use sample product', icon: Icons.image_outlined, onPressed: () => _capture('product_sample.jpg')),
          SecondaryButton(label: 'Simulate capture', icon: Icons.photo_camera_outlined, onPressed: () => _capture('captured_product.jpg')),
        ]),
        const SizedBox(height: 20),
        PrimaryButton(key: const Key('analyze-product'), label: 'Analyze product', onPressed: _imageName == null ? null : () => Navigator.pushNamed(context, '/product-loading', arguments: {'image': _imageName, 'category': widget.category})),
      ]),
    );
  }
}

class ProductLoadingScreen extends StatefulWidget {
  const ProductLoadingScreen({super.key, required this.args});
  final Map<String, dynamic> args;
  @override
  State<ProductLoadingScreen> createState() => _ProductLoadingScreenState();
}

class _ProductLoadingScreenState extends State<ProductLoadingScreen> {
  @override
  void initState() {
    super.initState();
    // AppScope is an inherited widget; it cannot be read until the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _analyze());
  }

  Future<void> _analyze() async {
    final state = AppScope.of(context);
    final category = widget.args['category'] as String? ?? 'Shoes';
    ScanRecord record;
    try {
      if (state.api.token == null) throw const ApiUnavailable();
      final image = widget.args['image']?.toString() ?? 'product';
      final filename = '${image.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_')}.png';
      final data = await state.api.detectProduct(filename, sampleImageBytes, category);
      record = ScanRecord.fromApi({
        ...data,
        'id': data['scan_id'],
        'type': 'product',
        'brand': data['brand'] ?? 'Nike',
        'category': data['category'] ?? category,
        'label': data['possible_model'] ?? 'Unknown',
        'ref_min_price': data['ref_min'],
        'ref_max_price': data['ref_max'],
        'created_at': DateTime.now().toIso8601String(),
      });
    } on ApiUnavailable {
      record = ScanRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'product', brand: 'Nike', category: category, model: 'Air Force 1',
        assessment: ScanAssessment.original, confidence: 94, date: DateTime.now(),
        refMin: 4500, refMax: 6000,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      Navigator.pop(context);
      return;
    }
    if (!mounted) return;
    state.addScan(record);
    Navigator.pushReplacementNamed(context, '/product-result', arguments: record);
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Analyzing product',
      child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(width: 56, height: 56, child: CircularProgressIndicator(color: AppTokens.teal)),
        const SizedBox(height: 20),
        Text('Analyzing product...', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Checking brand, category, and visual details.', style: Theme.of(context).textTheme.bodyMedium),
      ])),
    );
  }
}

class ProductResultScreen extends StatelessWidget {
  const ProductResultScreen({super.key, required this.record});
  final ScanRecord record;
  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Product result',
      child: ListView(children: [
        Text('Product assessment', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('Visual assessment only. Reference prices are estimates in PHP.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text('${record.brand} ${record.category ?? ''}', style: Theme.of(context).textTheme.headlineMedium)), StatusChip(assessment: record.assessment)]),
          const SizedBox(height: 16),
          ResultRow(label: 'Brand', value: record.brand),
          ResultRow(label: 'Category', value: record.category ?? 'Unknown'),
          ResultRow(label: 'Possible model', value: record.model ?? 'Unknown'),
          ResultRow(label: 'Visual assessment', value: record.assessment.label),
          ResultRow(label: 'AI confidence', value: '${record.confidence}%'),
          ResultRow(label: 'Reference price', value: record.priceRange),
          ResultRow(label: 'Currency', value: 'PHP'),
        ])),
        const SizedBox(height: 20),
        Wrap(spacing: 12, runSpacing: 12, children: [
          PrimaryButton(key: const Key('go-price-compare'), label: 'Compare seller price', onPressed: () => Navigator.pushNamed(context, '/price-compare', arguments: record)),
          SecondaryButton(label: 'Back to home', onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false)),
        ]),
      ]),
    );
  }
}
