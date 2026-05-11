import 'package:flutter/foundation.dart';
import '../data/models/user.dart';
import '../data/services/auth_service.dart';
import '../data/services/storage_service.dart';
import '../data/services/ws_service.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status   = AuthStatus.loading;
  AppUser?   _user;
  String?    _errorMsg;

  AuthStatus get status      => _status;
  AppUser?   get user        => _user;
  String?    get errorMessage => _errorMsg;
  bool       get isAuthed    => _status == AuthStatus.authenticated;
  bool       get isLoading   => _status == AuthStatus.loading;

  Future<void> init() async {
    final token = await StorageService.getAccessToken();
    if (token == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      _user   = await AuthService.getMe();
      _status = AuthStatus.authenticated;
      _connectWs();
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login({required String identifier, required String password}) async {
    _errorMsg = null;
    try {
      await AuthService.login(identifier: identifier, password: password);
      _user   = await AuthService.getMe();
      _status = AuthStatus.authenticated;
      _connectWs();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMsg = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String firstName, required String lastName,
    required String email,     required String phone,
    required String password,  required String passwordConfirm,
  }) async {
    _errorMsg = null;
    try {
      await AuthService.register(
        firstName: firstName, lastName: lastName,
        email: email, phone: phone,
        password: password, passwordConfirm: passwordConfirm,
      );
      _user   = await AuthService.getMe();
      _status = AuthStatus.authenticated;
      _connectWs();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMsg = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    WsService.instance.disconnect();
    await AuthService.logout();
    _user   = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    try {
      _user = await AuthService.getMe();
      notifyListeners();
    } catch (_) {}
  }

  void _connectWs() {
    WsService.instance.connect();
  }
}
