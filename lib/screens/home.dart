import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../app/theme.dart';
import '../widgets/common.dart';
/* ---------- home ---------- */

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return PageShell(
      title: 'LogoGuard',
      actions: [
        IconButton(key: const Key('nav-profile'), tooltip: 'Profile', onPressed: () => Navigator.pushNamed(context, '/profile'), icon: const Icon(Icons.person_outline)),
      ],
      child: ListView(children: [
        Text('Hello, ${state.name.isEmpty ? 'there' : state.name}', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('Pick a scan type. Results are visual assessments, not proof of authenticity.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 700;
          final cards = [
            _ActionCard(key: const Key('home-logo-scan'), icon: Icons.center_focus_strong_outlined, title: 'Logo scanner', body: 'Capture a close-up logo and check its visual details.', onTap: () => Navigator.pushNamed(context, '/logo-scan')),
            _ActionCard(key: const Key('home-product-scan'), icon: Icons.inventory_2_outlined, title: 'Product scanner', body: 'Scan the whole item for brand, model, and price range.', onTap: () => Navigator.pushNamed(context, '/product-scan')),
            _ActionCard(key: const Key('home-history'), icon: Icons.history, title: 'Scan history', body: 'Review past logo and product assessments.', onTap: () => Navigator.pushNamed(context, '/history')),
            _ActionCard(key: const Key('home-price'), icon: Icons.payments_outlined, title: 'Price check', body: 'Compare a seller price against a reference range in PHP.', onTap: () => Navigator.pushNamed(context, '/history')),
          ];
          if (wide) {
            return Wrap(spacing: 16, runSpacing: 16, children: cards.map((w) => SizedBox(width: (c.maxWidth - 16) / 2, child: w)).toList());
          }
          return Column(children: cards.map((w) => Padding(padding: const EdgeInsets.only(bottom: 12), child: w)).toList());
        }),
        const SizedBox(height: 24),
        Text('Recent scans', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        if (state.history.isEmpty)
          const EmptyHint(text: 'No scans yet. Start with a logo or product scan.')
        else
          ...state.history.take(3).map((r) => HistoryTile(record: r)),
      ]),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({super.key, required this.icon, required this.title, required this.body, required this.onTap});
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: AppTokens.tealSoft, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppTokens.teal)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(body, style: Theme.of(context).textTheme.bodyMedium),
            ])),
            const Icon(Icons.chevron_right, color: AppTokens.muted),
          ]),
        ),
      ),
    );
  }
}

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.record});
  final ScanRecord record;
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Icon(record.type == 'logo' ? Icons.center_focus_strong_outlined : Icons.inventory_2_outlined, color: AppTokens.teal),
        title: Text('${record.brand} ${record.type == 'logo' ? 'logo' : (record.category ?? 'product')}'),
        subtitle: Text('${record.date.year}-${record.date.month.toString().padLeft(2, '0')}-${record.date.day.toString().padLeft(2, '0')} · ${record.confidence}% confidence'),
        trailing: StatusChip(assessment: record.assessment),
        onTap: () => Navigator.pushNamed(context, record.type == 'logo' ? '/logo-result' : '/product-result', arguments: record),
      ),
    );
  }
}
