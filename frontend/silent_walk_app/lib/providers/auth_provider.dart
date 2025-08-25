import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  UserModel? _user;
  bool _loading = false;

  String? get token => _token;
  UserModel? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get loading => _loading;

  Future<bool> login(String emailOrPhone, String password, {String? fcmToken}) async {
    _loading = true;
    notifyListeners();
    try {
      final resp = await AuthService.login(emailOrPhone: emailOrPhone, password: password, fcmToken: fcmToken);
      if (resp.containsKey('token')) {
        _token = resp['token'] as String;
        _user = resp['user'] != null ? UserModel.fromJson(resp['user']) : null;
        _loading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      // ignore
    }
    _loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signup(String name, String email, String phone, String password) async {
    _loading = true;
    notifyListeners();
    try {
      final resp = await AuthService.signup(name: name, email: email, phone: phone, password: password);
      if (resp.containsKey('token')) {
        _token = resp['token'] as String;
        _user = resp['user'] != null ? UserModel.fromJson(resp['user']) : null;
        _loading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {}
    _loading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    _token = null;
    _user = null;
    notifyListeners();
  }
}
