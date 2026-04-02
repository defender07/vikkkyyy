import 'package:dummy/service/auth_service.dart';
import 'package:flutter/foundation.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _userId;
  String? _username;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  String? get username => _username;

  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    _isLoggedIn = await AuthService.isLoggedIn();
    if (_isLoggedIn) {
      _userId = await AuthService.userId;
      _username = await AuthService.username;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await AuthService.login(
      username: username,
      password: password,
    );

    _isLoading = false;
    _isLoggedIn = result['success'] == true;

    if (_isLoggedIn) {
      _userId = await AuthService.userId;
      _username = await AuthService.username;
    }

    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await AuthService.logout();
    _isLoggedIn = false;
    _userId = null;
    _username = null;

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> getAccessToken() async {
    return await AuthService.accessToken;
  }

  Future<bool> refreshToken() async {
    _isLoading = true;
    notifyListeners();

    final success = await AuthService.refreshAccessToken();

    _isLoading = false;
    notifyListeners();
    return success;
  }
}