import 'package:material_ui/material_ui.dart';

import 'api.dart';

void main() {
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key, this.api});
  final AdminApi? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LogoGuard Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        scaffoldBackgroundColor: const Color(0xFFF4F7F7),
        useMaterial3: true,
      ),
      home: AdminRoot(api: api),
    );
  }
}

class AdminRoot extends StatefulWidget {
  const AdminRoot({super.key, this.api});
  final AdminApi? api;
  @override
  State<AdminRoot> createState() => _AdminRootState();
}

class _AdminRootState extends State<AdminRoot> {
  late final AdminApi _api;
  bool _signedIn = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? AdminApi();
  }

  void _onSignedIn() => setState(() => _signedIn = true);

  void _signOut() {
    _api.token = null;
    _api.role = null;
    setState(() => _signedIn = false);
  }

  @override
  Widget build(BuildContext context) {
    return _signedIn
        ? AdminDashboard(api: _api, onSignOut: _signOut)
        : AdminLogin(api: _api, onSignedIn: _onSignedIn);
  }
}

class AdminLogin extends StatefulWidget {
  const AdminLogin({super.key, required this.api, required this.onSignedIn});
  final AdminApi api;
  final VoidCallback onSignedIn;
  @override
  State<AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<AdminLogin> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await widget.api.login(_email.text.trim(), _password.text);
      final user = data['user'];
      final role = user is Map ? user['role']?.toString() : null;
      if (role != 'admin') {
        widget.api.token = null;
        setState(() {
          _error = 'Admin access required';
          _busy = false;
        });
        return;
      }
      if (!mounted) return;
      widget.onSignedIn();
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('LogoGuard Admin', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text('Sign in with an administrator account.', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 20),
                  TextField(
                    key: const Key('admin-email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('admin-password'),
                    controller: _password,
                    obscureText: true,
                    onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, key: const Key('admin-login-error'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const Key('admin-login-submit'),
                    onPressed: _busy ? null : _submit,
                    child: Text(_busy ? 'Signing in...' : 'Sign in'),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key, required this.api, required this.onSignOut});
  final AdminApi api;
  final VoidCallback onSignOut;
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _stats = const {};
  List<Map<String, dynamic>> _users = const [];
  List<Map<String, dynamic>> _scans = const [];
  List<Map<String, dynamic>> _prices = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.api.stats(),
        widget.api.users(),
        widget.api.scans(),
        widget.api.prices(),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as Map<String, dynamic>;
        _users = results[1] as List<Map<String, dynamic>>;
        _scans = results[2] as List<Map<String, dynamic>>;
        _prices = results[3] as List<Map<String, dynamic>>;
        _loading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _editPrice(Map<String, dynamic> row) async {
    final priceId = _asInt(row['price_id']);
    if (priceId == null) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _PriceDialog(api: widget.api, row: row, priceId: priceId),
    );
    if (saved == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Price updated')));
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LogoGuard Admin'),
        actions: [
          if (widget.api.email != null)
            Center(child: Padding(padding: const EdgeInsets.only(right: 8), child: Text(widget.api.email!))),
          IconButton(key: const Key('admin-refresh'), tooltip: 'Refresh', onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
          TextButton(key: const Key('admin-sign-out'), onPressed: widget.onSignOut, child: const Text('Sign out')),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, key: const Key('admin-error')),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _load, child: const Text('Retry')),
                  ]),
                )
              : DefaultTabController(
                  length: 3,
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Wrap(spacing: 12, runSpacing: 12, children: [
                        _StatCard(label: 'Users', value: _stats['users']),
                        _StatCard(label: 'Logo scans', value: _stats['logo_scans']),
                        _StatCard(label: 'Product scans', value: _stats['product_scans']),
                        _StatCard(label: 'Products', value: _stats['products']),
                        _StatCard(label: 'Price rows', value: _stats['prices']),
                        _StatCard(label: 'Comparisons', value: _stats['comparisons']),
                      ]),
                    ),
                    const TabBar(tabs: [Tab(text: 'Users'), Tab(text: 'Recent scans'), Tab(text: 'Prices')]),
                    Expanded(
                      child: TabBarView(children: [
                        _buildUsers(),
                        _buildScans(),
                        _buildPrices(),
                      ]),
                    ),
                  ]),
                ),
    );
  }

  Widget _buildUsers() {
    if (_users.isEmpty) return const _Empty(text: 'No users yet.');
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _users.length,
      itemBuilder: (context, i) {
        final u = _users[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text('${u['email'] ?? '-'} (${u['role'] ?? 'user'})'),
            subtitle: Text('${u['name'] ?? '-'} · joined ${_fmtDate(u['created_at'])}'),
          ),
        );
      },
    );
  }

  Widget _buildScans() {
    if (_scans.isEmpty) return const _Empty(text: 'No scans yet.');
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _scans.length,
      itemBuilder: (context, i) {
        final s = _scans[i];
        final type = s['type']?.toString() ?? '';
        final title = type == 'logo'
            ? '${s['brand'] ?? '-'} · ${s['model'] ?? 'logo'}'
            : '${s['brand'] ?? '-'} ${s['category'] ?? ''} · ${s['model'] ?? 'product'}'.trim();
        final price = s['ref_min_price'] != null && s['ref_max_price'] != null
            ? ' · ₱${_numberText(s['ref_min_price'])}–₱${_numberText(s['ref_max_price'])}'
            : '';
        return Card(
          child: ListTile(
            leading: Icon(type == 'logo' ? Icons.center_focus_strong_outlined : Icons.inventory_2_outlined),
            title: Text(title),
            subtitle: Text('${s['user_email'] ?? '-'} · ${s['assessment'] ?? '-'} · ${s['confidence'] ?? 0}%$price\n${_fmtDate(s['created_at'])}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _buildPrices() {
    if (_prices.isEmpty) return const _Empty(text: 'No reference prices yet. Run documentation/seed.sql.');
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _prices.length,
      itemBuilder: (context, i) {
        final p = _prices[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: Text('${p['brand'] ?? '-'} ${p['category'] ?? ''} · ${p['model_name'] ?? '-'}'),
            subtitle: Text('₱${_numberText(p['min_price'])}–₱${_numberText(p['max_price'])} · ${p['condition_label'] ?? 'new'} · ${p['source'] ?? '-'}'),
            trailing: IconButton(
              key: Key('edit-price-${p['price_id']}'),
              tooltip: 'Edit price',
              onPressed: () => _editPrice(p),
              icon: const Icon(Icons.edit_outlined),
            ),
          ),
        );
      },
    );
  }
}

class _PriceDialog extends StatefulWidget {
  const _PriceDialog({required this.api, required this.row, required this.priceId});
  final AdminApi api;
  final Map<String, dynamic> row;
  final int priceId;
  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final TextEditingController _min;
  late final TextEditingController _max;
  late final TextEditingController _condition;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _min = TextEditingController(text: _numberText(widget.row['min_price']));
    _max = TextEditingController(text: _numberText(widget.row['max_price']));
    _condition = TextEditingController(text: widget.row['condition_label']?.toString() ?? 'new');
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    _condition.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final min = double.tryParse(_min.text.trim());
    final max = double.tryParse(_max.text.trim());
    if (min == null || max == null || min <= 0 || max <= 0) {
      setState(() => _error = 'Enter valid positive prices');
      return;
    }
    if (min > max) {
      setState(() => _error = 'Minimum price must be <= maximum price');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.updatePrice(
        widget.priceId,
        min,
        max,
        conditionLabel: _condition.text.trim().isEmpty ? 'new' : _condition.text.trim(),
        source: widget.row['source']?.toString(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.row['brand'] ?? ''} ${widget.row['model_name'] ?? ''}'.trim()),
      content: SizedBox(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _min, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Minimum price (PHP)')),
          const SizedBox(height: 10),
          TextField(controller: _max, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Maximum price (PHP)')),
          const SizedBox(height: 10),
          TextField(controller: _condition, decoration: const InputDecoration(labelText: 'Condition')),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'Saving...' : 'Save')),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final dynamic value;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('${value ?? 0}', style: Theme.of(context).textTheme.headlineSmall),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Center(child: Text(text));
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.round();
  return int.tryParse(value.toString().split('.').first);
}

String _numberText(dynamic value) {
  final n = value is num ? value : num.tryParse(value?.toString() ?? '');
  if (n == null) return value?.toString() ?? '-';
  return n == n.roundToDouble() ? n.round().toString() : n.toStringAsFixed(2);
}

String _fmtDate(dynamic value) {
  if (value == null) return '-';
  final text = value.toString();
  return text.length > 19 ? text.substring(0, 19).replaceFirst('T', ' ') : text.replaceFirst('T', ' ');
}
