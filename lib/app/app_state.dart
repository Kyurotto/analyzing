import 'package:material_ui/material_ui.dart';

import 'api_client.dart';

enum ScanAssessment { original, fake, inconclusive }

extension ScanAssessmentLabel on ScanAssessment {
  String get label => switch (this) {
        ScanAssessment.original => 'Potentially Original',
        ScanAssessment.fake => 'Potentially Fake',
        ScanAssessment.inconclusive => 'Inconclusive',
      };
  Color get color => switch (this) {
        ScanAssessment.original => const Color(0xFF0F766E),
        ScanAssessment.fake => const Color(0xFFB45309),
        ScanAssessment.inconclusive => const Color(0xFF6B7280),
      };
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.round();
  return int.tryParse(value.toString().split('.').first);
}

ScanAssessment _assessment(String? value) => switch (value) {
      'Potentially Original' => ScanAssessment.original,
      'Potentially Fake' => ScanAssessment.fake,
      _ => ScanAssessment.inconclusive,
    };

class ScanRecord {
  ScanRecord({
    required this.id,
    required this.type, // 'logo' or 'product'
    required this.brand,
    required this.assessment,
    required this.confidence,
    required this.date,
    this.category,
    this.model,
    this.refMin,
    this.refMax,
    this.sellerPrice,
  });

  factory ScanRecord.fromApi(Map<String, dynamic> json) => ScanRecord(
        id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        type: json['type']?.toString() ?? 'logo',
        brand: json['brand']?.toString() ?? 'Nike',
        assessment: _assessment(json['assessment']?.toString()),
        confidence: _asInt(json['confidence']) ?? 0,
        date: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
        category: json['category']?.toString(),
        model: json['label']?.toString() ?? json['possible_model']?.toString(),
        refMin: _asInt(json['ref_min_price'] ?? json['ref_min']),
        refMax: _asInt(json['ref_max_price'] ?? json['ref_max']),
        sellerPrice: _asInt(json['seller_price']),
      );

  final String id;
  final String type;
  final String brand;
  final ScanAssessment assessment;
  final int confidence;
  final DateTime date;
  final String? category;
  final String? model;
  final int? refMin;
  final int? refMax;
  final int? sellerPrice;

  String get priceRange => (refMin != null && refMax != null)
      ? '₱$refMin–₱$refMax'
      : 'N/A';
  String? get comparison {
    if (sellerPrice == null || refMin == null || refMax == null) return null;
    if (sellerPrice! < refMin!) return 'Below Reference';
    if (sellerPrice! > refMax!) return 'Above Reference';
    return 'Within Reference';
  }
}

class AppState extends ChangeNotifier {
  final ApiClient api = ApiClient();

  bool _loggedIn = false;
  String _name = '';
  String _email = '';
  String _role = '';

  bool get loggedIn => _loggedIn;
  String get name => _name;
  String get email => _email;
  String get role => _role;
  bool get isAdmin => _role == 'admin';
  bool get online => api.token != null;

  // Offline demo data; replaced by API history once a session is available.
  final List<ScanRecord> history = [
    ScanRecord(id: 's1', type: 'logo', brand: 'Nike', assessment: ScanAssessment.original, confidence: 96, date: DateTime(2026, 12, 20)),
    ScanRecord(id: 's2', type: 'product', brand: 'Adidas', category: 'Shoes', model: 'Superstar', assessment: ScanAssessment.inconclusive, confidence: 72, date: DateTime(2026, 12, 19), refMin: 3500, refMax: 5500),
  ];

  Future<String?> login(String email, String password) async {
    try {
      final data = await api.login(email, password);
      _applySession(data, fallbackEmail: email);
      await _loadHistoryQuietly();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on ApiUnavailable {
      _startOfflineSession(email);
      return null;
    }
  }

  Future<String?> register(String name, String email, String password) async {
    try {
      await api.register(name, email, password);
      final data = await api.login(email, password);
      _applySession(data, fallbackEmail: email, fallbackName: name);
      await _loadHistoryQuietly();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on ApiUnavailable {
      _email = email;
      _name = name;
      _loggedIn = true;
      notifyListeners();
      return null;
    }
  }

  void _applySession(Map<String, dynamic> data, {required String fallbackEmail, String? fallbackName}) {
    api.token = data['access_token']?.toString();
    final user = data['user'];
    _email = fallbackEmail;
    _name = fallbackName ?? (user is Map ? user['name']?.toString() : null) ?? fallbackEmail.split('@').first;
    _role = user is Map ? user['role']?.toString() ?? '' : '';
    _loggedIn = true;
    notifyListeners();
  }

  void _startOfflineSession(String email) {
    _email = email;
    _name = email.split('@').first;
    _role = '';
    _loggedIn = true;
    notifyListeners();
  }

  Future<void> _loadHistoryQuietly() async {
    if (api.token == null) return;
    try {
      final data = await api.history();
      final rows = <dynamic>[
        ...(data['logo_scans'] as List? ?? const []),
        ...(data['product_scans'] as List? ?? const []),
      ];
      history
        ..clear()
        ..addAll(rows.whereType<Map>().map((row) => ScanRecord.fromApi(Map<String, dynamic>.from(row))));
      notifyListeners();
    } catch (_) {
      // Keep the last known history if the API cannot serve it.
    }
  }

  Future<void> refreshHistory() => _loadHistoryQuietly();

  void logout() {
    api.token = null;
    _loggedIn = false;
    _name = '';
    _email = '';
    _role = '';
    notifyListeners();
  }

  void addScan(ScanRecord record) {
    history.insert(0, record);
    notifyListeners();
  }

  void updateSellerPrice(String id, int price) {
    final i = history.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final old = history[i];
    history[i] = ScanRecord(
      id: old.id, type: old.type, brand: old.brand, assessment: old.assessment,
      confidence: old.confidence, date: old.date, category: old.category,
      model: old.model, refMin: old.refMin, refMax: old.refMax, sellerPrice: price,
    );
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
