import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';

class MenuIdea {
  const MenuIdea({
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.minutes,
  });
  final String title, ingredients, steps;
  final int minutes;
  factory MenuIdea.fromJson(Map<String, dynamic> j) => MenuIdea(
    title: j['name']?.toString() ?? j['title']?.toString() ?? 'Meal idea',
    ingredients: (j['matchingIngredients'] as List? ?? const []).join(', '),
    steps: j['instructions']?.toString() ?? j['description']?.toString() ?? '',
    minutes: (j['minutes'] as num?)?.toInt() ?? 0,
  );
}

class MenuRepository {
  MenuRepository(this.api);
  final ApiClient api;
  Future<List<MenuIdea>> suggestions() async {
    final data = await api.get('/api/menu-suggestions') as List;
    return data
        .map((e) => MenuIdea.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class MenuViewModel extends ChangeNotifier {
  MenuViewModel(this.repository);
  final MenuRepository repository;
  List<MenuIdea> ideas = [];
  bool loading = false;
  String? error;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      ideas = await repository.suggestions();
    } catch (e) {
      error = repository.api.messageFor(e);
    }
    loading = false;
    notifyListeners();
  }
}
