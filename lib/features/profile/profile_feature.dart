import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this.api);
  final ApiClient api;
  Map<String, dynamic> profile = {};
  bool loading = false;
  String? error;
  String get language => profile['preferredLanguage']?.toString() ?? 'en';

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      profile = Map<String, dynamic>.from(await api.get('/api/profile') as Map);
      error = null;
    } catch (e) {
      error = api.messageFor(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> setLanguage(String language) async {
    try {
      profile = Map<String, dynamic>.from(
        await api.patch(
              '/api/profile',
              data: {
                'displayName': profile['displayName']?.toString() ?? '',
                'preferredLanguage': language,
              },
            )
            as Map,
      );
      notifyListeners();
      return true;
    } catch (e) {
      error = api.messageFor(e);
      notifyListeners();
      return false;
    }
  }
}
