// lib/services/walk_service.dart
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import 'api_service.dart';
import '../constants/constants.dart';

class WalkService {
  // Start walk: POST /walks
  static Future<Map<String, dynamic>> startWalk({
    required String token,
    List<String>? guardianIds,
  }) async {
    final url = AppConstants.walks;
    final body = {
      if (guardianIds != null) 'guardianIds': guardianIds,
    };
    print("WalkService.startWalk → POST $url");
    print("Body: $body");
    final res = await ApiService.post(url, body, token: token);
    print("Response: $res");
    return res;
  }

  // Add locations: POST /walks/:id/locations
  static Future<Map<String, dynamic>> addLocations({
    required String token,
    required String sessionId,
    required List<Map<String, dynamic>> points,
  }) async {
    final url = AppConstants.walkLocations(sessionId);
    final body = {'points': points};
    print("WalkService.addLocations → POST $url");
    print("Body: $body");
    final res = await ApiService.post(url, body, token: token);
    print("Response: $res");
    return res;
  }

  // End walk: PATCH /walks/:id/end
  static Future<Map<String, dynamic>> endWalk({
    required String token,
    required String sessionId,
  }) async {
    final url = AppConstants.endWalk(sessionId);
    print("WalkService.endWalk → PATCH $url");
    final res = await ApiService.patch(url, {}, token: token);
    print("Response: $res");
    return res;
  }

  // Get my walks
  static Future<Map<String, dynamic>> getMyWalks({
    required String token,
  }) async {
    final url = AppConstants.walks;
    print("WalkService.getMyWalks → GET $url");
    final res = await ApiService.get(url, token: token);
    print("Response: $res");
    return res;
  }

}
