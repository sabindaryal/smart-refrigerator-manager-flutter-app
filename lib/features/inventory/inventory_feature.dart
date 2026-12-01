import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';

class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.expiryDate,
    this.category = '',
    this.needsRestock = false,
  });
  final int id;
  final String name;
  final double quantity;
  final String unit;
  final DateTime expiryDate;
  final String category;
  final bool needsRestock;
  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
    id: (json['id'] as num).toInt(),
    name: json['name']?.toString() ?? '',
    quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
    unit: json['unit']?.toString() ?? 'piece',
    expiryDate:
        DateTime.tryParse(json['expiryDate']?.toString() ?? '') ??
        DateTime.now(),
    category: json['category']?.toString() ?? '',
    needsRestock: json['needsRestock'] == true,
  );
}

class FoodRepository {
  FoodRepository(this.api);
  final ApiClient api;
  Future<List<FoodItem>> list() async => (await api.get('/api/foods') as List)
      .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
      .toList();
  Future<void> add({
    required String name,
    required double quantity,
    required String unit,
    required DateTime expiry,
    required String category,
  }) async {
    await api.post(
      '/api/foods',
      data: {
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'expiryDate': expiry.toIso8601String().split('T').first,
        'category': category,
        'storageType': 'fresh',
      },
    );
  }

  Future<void> consume(int id, double quantity) async {
    await api.post('/api/foods/$id/consume', data: {'quantity': quantity});
  }

  Future<void> waste(int id, double quantity, String reason) async {
    await api.post(
      '/api/foods/$id/waste',
      data: {'quantity': quantity, 'reason': reason},
    );
  }

  Future<void> delete(int id) async {
    await api.delete('/api/foods/$id');
  }
}

class InventoryViewModel extends ChangeNotifier {
  InventoryViewModel(this.repository);
  final FoodRepository repository;
  List<FoodItem> foods = [];
  bool loading = false;
  String? error;
  int get expiringCount => foods
      .where(
        (f) =>
            f.expiryDate.difference(DateTime.now()).inDays <= 3 &&
            !f.expiryDate.isBefore(
              DateTime.now().subtract(const Duration(days: 1)),
            ),
      )
      .length;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      foods = await repository.list();
    } catch (e) {
      error = repository.api.messageFor(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> add({
    required String name,
    required double quantity,
    required String unit,
    required DateTime expiry,
    required String category,
  }) async => _mutate(
    () => repository.add(
      name: name,
      quantity: quantity,
      unit: unit,
      expiry: expiry,
      category: category,
    ),
  );
  Future<bool> consume(int id, double quantity) async =>
      _mutate(() => repository.consume(id, quantity));
  Future<bool> waste(int id, double quantity, String reason) async =>
      _mutate(() => repository.waste(id, quantity, reason));
  Future<bool> delete(int id) async => _mutate(() => repository.delete(id));
  Future<bool> _mutate(Future<void> Function() action) async {
    try {
      await action();
      await load();
      return true;
    } catch (e) {
      error = repository.api.messageFor(e);
      notifyListeners();
      return false;
    }
  }
}
