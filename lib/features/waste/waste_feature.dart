import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';

class WasteEntry {
  const WasteEntry({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.reason,
    required this.date,
  });
  final String name, unit, reason;
  final double quantity;
  final DateTime date;
  factory WasteEntry.fromJson(Map<String, dynamic> j) => WasteEntry(
    name: j['foodName']?.toString() ?? '',
    quantity: (j['quantity'] as num?)?.toDouble() ?? 0,
    unit: j['unit']?.toString() ?? '',
    reason: j['reason']?.toString() ?? '',
    date:
        DateTime.tryParse(j['recordedAt']?.toString() ?? '') ?? DateTime.now(),
  );
}

class WasteRepository {
  WasteRepository(this.api);
  final ApiClient api;
  Future<List<WasteEntry>> list() async => (await api.get('/api/waste') as List)
      .map((e) => WasteEntry.fromJson(e as Map<String, dynamic>))
      .toList();
}

class WasteViewModel extends ChangeNotifier {
  WasteViewModel(this.repository);
  final WasteRepository repository;
  List<WasteEntry> entries = [];
  bool loading = false;
  String? error;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      entries = await repository.list();
    } catch (e) {
      error = repository.api.messageFor(e);
    }
    loading = false;
    notifyListeners();
  }
}
