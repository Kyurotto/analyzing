import 'package:material_ui/material_ui.dart';

import '../app/api_client.dart';
import '../app/app_state.dart';
import '../app/theme.dart';
import '../widgets/common.dart';
import 'home.dart';
/* ---------- price compare ---------- */

class PriceCompareScreen extends StatefulWidget {
  const PriceCompareScreen({super.key, required this.record});
  final ScanRecord record;
  @override
  State<PriceCompareScreen> createState() => _PriceCompareScreenState();
}

class _PriceCompareScreenState extends State<PriceCompareScreen> {
  final _controller = TextEditingController();
  String? _result;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final price = widget.record.sellerPrice;
    if (price != null) {
      _controller.text = price.toString();
      _result = widget.record.comparison;
    }
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _compare() async {
    final value = double.tryParse(_controller.text.trim());
    if (value == null || !value.isFinite || value <= 0) {
      setState(() => _result = 'Enter a valid price greater than 0');
      return;
    }
    final r = widget.record;
    final min = r.refMin;
    final max = r.refMax;
    if (min == null || max == null) {
      setState(() => _result = 'No reference price for this scan');
      return;
    }
    final state = AppScope.of(context);
    String result;
    setState(() => _busy = true);
    try {
      if (state.api.token == null) throw const ApiUnavailable();
      final data = r.type == 'product' && int.tryParse(r.id) != null
          ? await state.api.priceCompareScan(r.id, value)
          : await state.api.priceCompare(value, min.toDouble(), max.toDouble());
      result = data['result']?.toString() ?? 'Within Reference';
    } on ApiUnavailable {
      result = value < min
          ? 'Below Reference'
          : value > max
              ? 'Above Reference'
              : 'Within Reference';
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) return;
    state.updateSellerPrice(r.id, value.round());
    setState(() {
      _result = result;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    return PageShell(
      title: 'Price comparison',
      child: ListView(children: [
        Text('Compare seller price', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('Reference prices are estimates. A low price does not prove a product is fake.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ResultRow(label: 'Product', value: '${r.brand} ${r.model ?? r.category ?? ''}'.trim()),
          ResultRow(label: 'Reference price', value: r.priceRange),
          const SizedBox(height: 8),
          TextField(
            key: const Key('seller-price'),
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Seller price (PHP)', prefixText: '₱ '),
          ),
          const SizedBox(height: 14),
          PrimaryButton(key: const Key('compare-price'), label: 'Compare price', onPressed: _busy ? null : _compare),
          if (_result != null) ...[
            const SizedBox(height: 16),
            Container(
              key: const Key('price-result'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTokens.tealSoft, borderRadius: BorderRadius.circular(12)),
              child: Text('Result: $_result', style: const TextStyle(color: AppTokens.teal, fontWeight: FontWeight.w700)),
            ),
          ],
        ])),
      ]),
    );
  }
}

/* ---------- history & profile ---------- */

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    // AppScope is an inherited widget; it cannot be read until the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => AppScope.of(context).refreshHistory());
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return PageShell(
      title: 'Scan history',
      child: state.history.isEmpty
          ? const Center(child: EmptyHint(text: 'No scans yet.'))
          : ListView(children: [
              Text('Your scans', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Tap a record to view its result.', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              ...state.history.map((r) => HistoryTile(record: r)),
            ]),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return PageShell(
      title: 'Profile',
      child: ListView(children: [
        SectionCard(child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: AppTokens.tealSoft, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.person_outline, color: AppTokens.teal)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(state.name.isEmpty ? 'LogoGuard user' : state.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(state.email.isEmpty ? 'No email' : state.email, style: Theme.of(context).textTheme.bodyMedium),
          ])),
        ])),
        const SizedBox(height: 16),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Account', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Accounts and scans sync with the backend when it is reachable; offline sessions use local demo data.', style: Theme.of(context).textTheme.bodyMedium),
        ])),
        if (state.isAdmin) ...[
          const SizedBox(height: 12),
          SecondaryButton(
            key: const Key('open-admin'),
            label: 'Admin dashboard',
            icon: Icons.admin_panel_settings_outlined,
            onPressed: () => Navigator.pushNamed(context, '/admin'),
          ),
        ],
        const SizedBox(height: 20),
        SecondaryButton(key: const Key('logout'), label: 'Sign out', icon: Icons.logout, onPressed: () {
          state.logout();
          Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
        }),
      ]),
    );
  }
}
