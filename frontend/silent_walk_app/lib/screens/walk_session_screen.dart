import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import '../models/walk_session.dart' show LatLngPoint;
import '../widgets/map_widget.dart';
import '../widgets/custom_button.dart';

/// OPTIONAL: put your OpenRouteService API key here (or leave null to use OSRM fallback)
const String? kOpenRouteServiceApiKey = null; // e.g. 'YOUR_ORS_KEY'

class WalkSessionScreen extends StatefulWidget {
  final gmaps.LatLng startPoint;
  final gmaps.LatLng endPoint;

  const WalkSessionScreen({
    super.key,
    required this.startPoint,
    required this.endPoint,
  });

  @override
  State<WalkSessionScreen> createState() => _WalkSessionScreenState();
}

class _WalkSessionScreenState extends State<WalkSessionScreen> {
  Timer? _timer;
  Timer? _walkerTimer;
  int _seconds = 0;
  bool _ending = false;
  gmaps.GoogleMapController? _mapController;

  /// The full planned route (decoded from routing service).
  List<LatLngPoint> _route = [];

  /// The path we've "walked" so far (what you render as polyline).
  final List<LatLngPoint> _path = [];

  /// Which index of `_route` we are currently at.
  int _routeIndex = 0;

  @override
  void initState() {
    super.initState();

    // Start path with the Start point
    _path.add(LatLngPoint(
      latitude: widget.startPoint.latitude,
      longitude: widget.startPoint.longitude,
    ));

    _startSessionTimer();
    _prepareRoute(); // fetch & start moving along the real route
  }

  @override
  void dispose() {
    _timer?.cancel();
    _walkerTimer?.cancel();
    super.dispose();
  }

  // ─────────────────────────── TIMER (elapsed seconds) ───────────────────────────
  void _startSessionTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  String _formatDuration(int secs) {
    final d = Duration(seconds: secs);
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}";
  }

  // ───────────────────────────── ROUTING PIPELINE ─────────────────────────────
  Future<void> _prepareRoute() async {
    debugPrint('🚶 [Route] Preparing route from '
        '${widget.startPoint.latitude},${widget.startPoint.longitude} '
        'to ${widget.endPoint.latitude},${widget.endPoint.longitude}');

    List<LatLngPoint> route = [];

    // 1) Try ORS (walking) if key is present
    if (kOpenRouteServiceApiKey != null && kOpenRouteServiceApiKey!.isNotEmpty) {
      try {
        route = await _fetchRouteFromORS();
      } catch (e, st) {
        debugPrint('❌ [Route][ORS] Exception: $e\n$st');
      }
    } else {
      debugPrint('ℹ️ [Route] ORS key not set. Skipping ORS and using OSRM fallback.');
    }

    // 2) Fallback to OSRM if ORS failed/empty
    if (route.isEmpty) {
      try {
        route = await _fetchRouteFromOSRM();
      } catch (e, st) {
        debugPrint('❌ [Route][OSRM] Exception: $e\n$st');
      }
    }

    if (route.isEmpty) {
      debugPrint('🚫 [Route] No route found from any source.');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not fetch a route.')),
      );
      return;
    }

    debugPrint('✅ [Route] Got ${route.length} points.');
    if (!mounted) return;
    setState(() {
      _route = route;
      // Start walking from the *next* point if the first is the same as start
      _routeIndex = 1;
    });

    _startWalkingAlongRoute();
  }

  Future<List<LatLngPoint>> _fetchRouteFromORS() async {
    final start = '${widget.startPoint.longitude},${widget.startPoint.latitude}'; // lon,lat
    final end = '${widget.endPoint.longitude},${widget.endPoint.latitude}';     // lon,lat

    final url =
        'https://api.openrouteservice.org/v2/directions/foot-walking'
        '?api_key=$kOpenRouteServiceApiKey'
        '&start=$start&end=$end'
        '&instructions=false&geometries=geojson';

    debugPrint('🌐 [ORS] GET $url');

    final resp = await http.get(Uri.parse(url));
    debugPrint('🌐 [ORS] status=${resp.statusCode}');
    if (resp.statusCode != 200) {
      debugPrint('🌐 [ORS] body=${resp.body}');
      return [];
    }

    final Map<String, dynamic> data = json.decode(resp.body);
    // Expected: { "features": [ { "geometry": {"coordinates":[ [lon,lat], ... ] } } ] }
    final features = data['features'] as List?;
    if (features == null || features.isEmpty) {
      debugPrint('🌐 [ORS] No features in response.');
      return [];
    }

    final geometry = features.first['geometry'] as Map<String, dynamic>?;
    final coords = geometry?['coordinates'] as List?;
    if (coords == null || coords.isEmpty) {
      debugPrint('🌐 [ORS] No coordinates in geometry.');
      return [];
    }

    final points = coords.map((c) {
      final lon = (c[0] as num).toDouble();
      final lat = (c[1] as num).toDouble();
      return LatLngPoint(latitude: lat, longitude: lon);
    }).toList();

    debugPrint('🌐 [ORS] Decoded ${points.length} coordinate points.');
    return points;
  }

  Future<List<LatLngPoint>> _fetchRouteFromOSRM() async {
    try {
      // Base OSRM server
      const base = 'https://router.project-osrm.org/route/v1';

      // Coordinates string (lon,lat;lon,lat)
      final coordString =
          '${widget.startPoint.longitude},${widget.startPoint.latitude};'
          '${widget.endPoint.longitude},${widget.endPoint.latitude}';

      // Common query params
      const query = '?overview=full&geometries=geojson&steps=false';

      // Try walking profile first
      var url = '$base/foot/$coordString$query';
      debugPrint('🌐 [OSRM] GET walking: $url');
      var resp = await http.get(Uri.parse(url));
      debugPrint('🌐 [OSRM] Walking status=${resp.statusCode}');

      if (resp.statusCode != 200) {
        // Fallback to driving if walking fails
        debugPrint('⚠️ [OSRM] Walking failed. Falling back to driving…');
        url = '$base/driving/$coordString$query';
        debugPrint('🌐 [OSRM] GET driving: $url');
        resp = await http.get(Uri.parse(url));
        debugPrint('🌐 [OSRM] Driving status=${resp.statusCode}');

        if (resp.statusCode != 200) {
          debugPrint('❌ [OSRM] Both walking & driving failed. Body=${resp.body}');
          return [];
        }
      }

      // Parse JSON response
      final Map<String, dynamic> data = json.decode(resp.body);
      final routes = data['routes'] as List?;
      if (routes == null || routes.isEmpty) {
        debugPrint('⚠️ [OSRM] No routes found in response.');
        return [];
      }

      final geometry = routes.first['geometry'] as Map<String, dynamic>?;
      final geometryCoords = geometry?['coordinates'] as List?;
      if (geometryCoords == null || geometryCoords.isEmpty) {
        debugPrint('⚠️ [OSRM] No coordinates in geometry.');
        return [];
      }

      // Convert to LatLngPoint
      final points = geometryCoords.map<LatLngPoint>((c) {
        final lon = (c[0] as num).toDouble();
        final lat = (c[1] as num).toDouble();
        return LatLngPoint(latitude: lat, longitude: lon);
      }).toList();

      debugPrint('✅ [OSRM] Decoded ${points.length} coordinate points.');
      return points;
    } catch (e, st) {
      debugPrint('❌ [OSRM] Exception: $e\n$st');
      return [];
    }
  }


  // ───────────────────────── SIMULATE WALKING THE ROUTE ─────────────────────────
  void _startWalkingAlongRoute() {
    _walkerTimer?.cancel();
    if (_route.length <= 1) {
      debugPrint('ℹ️ [Walk] Route too short to simulate.');
      return;
    }

    debugPrint('▶️ [Walk] Starting simulation along route…');

    _walkerTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_routeIndex >= _route.length) {
        debugPrint('🏁 [Walk] Reached end of route.');
        timer.cancel();
        return;
      }

      final next = _route[_routeIndex];
      setState(() => _path.add(next));
      _routeIndex++;

      // Center camera on the new point
      _mapController?.animateCamera(
        gmaps.CameraUpdate.newLatLng(
          gmaps.LatLng(next.latitude, next.longitude),
        ),
      );

      debugPrint('🚶 [Walk] Step $_routeIndex / ${_route.length} '
          '→ (${next.latitude.toStringAsFixed(6)}, ${next.longitude.toStringAsFixed(6)})');
    });
  }

  // ───────────────────────────── UTILITIES ─────────────────────────────
  double _computeDistance(List<LatLngPoint> pts) {
    double distance = 0.0;
    for (int i = 1; i < pts.length; i++) {
      distance += _haversineDistance(pts[i - 1], pts[i]);
    }
    return distance; // meters
  }

  double _haversineDistance(LatLngPoint p1, LatLngPoint p2) {
    const R = 6371000.0; // meters
    final dLat = _degToRad(p2.latitude - p1.latitude);
    final dLon = _degToRad(p2.longitude - p1.longitude);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(p1.latitude)) *
            cos(_degToRad(p2.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _degToRad(double deg) => deg * (pi / 180);

  // ────────────────────────────── UI ──────────────────────────────
  @override
  Widget build(BuildContext context) {
    final current = _path.isNotEmpty ? _path.last : null;
    final destination = LatLngPoint(
      latitude: widget.endPoint.latitude,
      longitude: widget.endPoint.longitude,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Walk Session')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: MapWidget(
                path: _path,
                current: current,
                destination: destination,
                onMapCreated: (controller) {
                  _mapController = controller;
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Text(
                    'Time elapsed: ${_formatDuration(_seconds)}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Distance: ${(_computeDistance(_path) / 1000).toStringAsFixed(2)} km',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Stop Walk',
                          color: Colors.redAccent,
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Confirm Stop'),
                                content: const Text('Do you want to end the walk?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('No'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Yes'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              setState(() => _ending = true);
                              await Future.delayed(const Duration(milliseconds: 400));
                              setState(() => _ending = false);
                              if (!mounted) return;
                              Navigator.pop(context);
                            }
                          },
                          loading: _ending,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        tooltip: 'Center on current',
                        onPressed: () {
                          final p = _path.isNotEmpty ? _path.last : null;
                          if (p != null) {
                            _mapController?.animateCamera(
                              gmaps.CameraUpdate.newLatLng(
                                gmaps.LatLng(p.latitude, p.longitude),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.my_location),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
