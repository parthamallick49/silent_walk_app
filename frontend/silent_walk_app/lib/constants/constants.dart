import 'package:flutter/material.dart';

class AppConstants {
  // NOTE: Update baseUrl for emulator or real device.
  // For Android emulator: use 10.0.2.2
  // For iOS simulator: use localhost
  // For real device: use your machine IP, e.g., http://192.168.1.100:8080/api
  static const String baseUrl = "http://10.0.2.2:8080/api";

  // Auth
  static const String signup = "$baseUrl/auth/signup";
  static const String login = "$baseUrl/auth/login";

  // Walks
  static const String walks = "$baseUrl/walk"; // POST start, GET list
  static String walkLocations(String id) => "$baseUrl/walk/$id/locations"; // POST
  static String endWalk(String id) => "$baseUrl/walk/$id/end"; // PATCH

  // Users (guardians)
  static const String addGuardian = "$baseUrl/users/add-guardian";
  static const String me = "$baseUrl/users/me";

  // Google Maps
  // Put your Google Maps API key here only for client side reference (platform integration needed separately)
  static const String googleMapsApiKey = "AIzaSyAiKLLMN3NySysKKR6h84dUwuwvt6uCrYs";

  // Theme
  static const Color primaryColor = Color(0xFF1565C0); // blue 700
  static const Color accentColor = Color(0xFFFFA726);  // orange 400
  static const String fontFamily = "Poppins";
}
