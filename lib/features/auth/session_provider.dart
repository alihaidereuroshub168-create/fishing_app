import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/api/api_client.dart';
import '../../data/models/user.dart';
import '../favoritos/favoritos_provider.dart';
import '../historial/orders_provider.dart';

/// Current login session: token + logged-in user.
class Session {
  const Session({this.user, this.token});

  final User? user;
  final String? token;

  bool get isLoggedIn => token != null && user != null;
}

final sessionProvider = NotifierProvider<SessionNotifier, Session>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<Session> {
  static const String _tokenKey = 'auth_token';

  @override
  Session build() => const Session();

  /// Loads the saved token and checks it with GET /api/auth/me.
  Future<void> restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString(_tokenKey);
    if (token == null) return;

    ApiClient.instance.token = token;
    try {
      final dynamic data = await ApiClient.instance.get('/api/auth/me');
      state = Session(
        user: User.fromJson(data['user'] as Map<String, dynamic>),
        token: token,
      );
    } catch (_) {
      ApiClient.instance.token = null;
      await prefs.remove(_tokenKey);
    }
  }

  Future<void> login(String email, String password) async {
    final dynamic data = await ApiClient.instance.post(
      '/api/auth/login',
      body: {'email': email, 'password': password},
    );
    await _saveSession(data);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String restaurantName,
    required String address,
  }) async {
    final dynamic data = await ApiClient.instance.post(
      '/api/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'restaurantName': restaurantName,
        'address': address,
      },
    );
    await _saveSession(data);
  }

  Future<void> _saveSession(dynamic data) async {
    final String token = data['token'] as String;
    final User user = User.fromJson(data['user'] as Map<String, dynamic>);

    ApiClient.instance.token = token;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);

    ref.invalidate(favoritosProvider);
    ref.invalidate(ordersProvider);
    state = Session(user: user, token: token);
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String restaurantName,
    required String address,
  }) async {
    final dynamic data = await ApiClient.instance.put(
      '/api/profile',
      body: {
        'name': name,
        'email': email,
        'restaurantName': restaurantName,
        'address': address,
      },
    );
    state = Session(
      user: User.fromJson(data['user'] as Map<String, dynamic>),
      token: state.token,
    );
  }

  Future<void> logout() async {
    ApiClient.instance.token = null;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    ref.invalidate(favoritosProvider);
    ref.invalidate(ordersProvider);
    state = const Session();
  }

  /// Requests a password reset code.
  /// Returns the code when the server includes it (dev mode), else null.
  Future<String?> requestPasswordReset(String email) async {
    final dynamic data = await ApiClient.instance.post(
      '/api/auth/forgot-password',
      body: {'email': email},
    );
    return data is Map ? data['code'] as String? : null;
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await ApiClient.instance.post(
      '/api/auth/reset-password',
      body: {'email': email, 'code': code, 'newPassword': newPassword},
    );
  }
}
