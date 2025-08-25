import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../constants/constants.dart';

class AuthService {
  static Future<Map<String, dynamic>> signup({required String name, String? email, String? phone, required String password}) {
    final body = {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    };
    return ApiService.post(AppConstants.signup, body);
  }

  static Future<Map<String, dynamic>> login({required String emailOrPhone, required String password, String? fcmToken}) {
    final body = {
      'emailOrPhone': emailOrPhone,
      'password': password,
      if (fcmToken != null) 'fcmToken': fcmToken,
    };
    return ApiService.post(AppConstants.login, body);
  }
}
