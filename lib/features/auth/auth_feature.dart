import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';

class AuthRepository {
  AuthRepository(this.api);
  final ApiClient api;

  Future<Map<String, dynamic>?> restore() async {
    final data = await api.get('/api/auth/status') as Map<String, dynamic>;
    if (data['isLoggedIn'] != true) return null;
    return {'username': data['username'] as String? ?? ''};
  }

  Future<Map<String, dynamic>> login(String username, String password) async =>
      await api.post(
            '/api/auth/login',
            data: {'username': username, 'password': password},
          )
          as Map<String, dynamic>;
  Future<void> register(String username, String email, String password) async {
    await api.post(
      '/api/auth/register',
      data: {'username': username, 'email': email, 'password': password},
    );
  }

  Future<void> requestReset(String email) async {
    await api.post('/api/auth/forgot-password', data: {'email': email});
  }

  Future<void> resetPassword(String email, String code, String password) async {
    await api.post(
      '/api/auth/reset-password',
      data: {'email': email, 'code': code, 'password': password},
    );
  }

  Future<void> logout() async {
    await api.post('/api/auth/logout');
  }
}

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.repository);
  final AuthRepository repository;
  Map<String, dynamic>? user;
  bool loading = true;
  String? error;
  bool get signedIn => user != null;

  Future<void> restoreSession() async {
    loading = true;
    notifyListeners();
    try {
      user = await repository.restore();
    } catch (_) {
      user = null;
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async => _run(() async {
    user = await repository.login(username.trim(), password);
  });
  Future<bool> register(String username, String email, String password) async =>
      _run(() async {
        await repository.register(username.trim(), email.trim(), password);
      });
  Future<bool> requestReset(String email) async => _run(() async {
    await repository.requestReset(email.trim());
  });
  Future<bool> resetPassword(
    String email,
    String code,
    String password,
  ) async => _run(() async {
    await repository.resetPassword(email.trim(), code.trim(), password);
  });
  Future<void> logout() async {
    try {
      await repository.logout();
    } finally {
      user = null;
      notifyListeners();
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = repository.api.messageFor(e);
      loading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    error = null;
    notifyListeners();
  }
}
