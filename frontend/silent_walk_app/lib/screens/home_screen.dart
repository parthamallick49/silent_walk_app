import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:provider/provider.dart';
import 'package:silent_walk_app/screens/walk_setup_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/walk_provider.dart';
import '../widgets/custom_button.dart';
import 'walk_session_screen.dart';
import '../models/walk_session.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _starting = false;
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    final wp = Provider.of<WalkProvider>(context, listen: false);
    wp.startSocket("http://10.0.2.2:8080"); // TODO: move to constants

    // start timer if walking
    if (wp.isWalking) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(int secs) {
    final d = Duration(seconds: secs);
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}";
  }

  double _computeDistance(List<LatLngPoint> path) {
    double distance = 0.0;
    for (int i = 1; i < path.length; i++) {
      final p1 = path[i - 1];
      final p2 = path[i];
      distance += _haversineDistance(p1.latitude, p1.longitude, p2.latitude, p2.longitude);
    }
    return distance; // in meters
  }

  double _haversineDistance(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000; // meters
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a =
        (sin(dLat / 2) * sin(dLat / 2)) +
            cos(_degToRad(lat1)) * cos(_degToRad(lat2)) *
                (sin(dLon / 2) * sin(dLon / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _degToRad(double deg) => deg * (pi / 180);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final wp = Provider.of<WalkProvider>(context);

    final user = auth.user;
    final WalkSessionModel? session = wp.currentSession;

    // Update timer if session started after home opened
    if (session != null && _timer == null) _startTimer();

    final path = session?.path ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SilentWalk', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout),
            onPressed: () {
              auth.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                  child: Text(
                    (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : 'U',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                title: Text(user?.name ?? 'User', style: Theme.of(context).textTheme.titleMedium),
                subtitle: Text(user?.email ?? user?.phone ?? '', style: Theme.of(context).textTheme.bodySmall),
              ),
            ),
            const SizedBox(height: 28),

            // Start Walk button
            /*Center(
              child: _starting
                  ? const CircularProgressIndicator()
                  : CustomButton(
                text: session == null ? '🚶 Start Walk' : '🚶 Resume Walk',
                onPressed: () async {
                  if (session == null) {
                    setState(() => _starting = true);
                    final ok = await wp.startWalk(auth.token ?? '', guardians: []);
                    setState(() => _starting = false);

                    if (ok && wp.currentSession != null) {
                      _startTimer();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Could not start walk. Try again!')),
                      );
                    }
                  } else {
                    // navigate to session screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WalkSessionScreen(sessionId: session.id),
                      ),
                    );
                  }
                },
              ),
            ),*/
            // Start Walk button
            /*Center(
              child: _starting
                  ? const CircularProgressIndicator()
                  : CustomButton(
                text: session == null ? '🚶 Start Walk' : '🚶 Resume Walk',
                onPressed: () {
                  if (session == null) {
                    // Navigate to WalkSetupScreen to select start/end
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WalkSetupScreen()),
                    );
                  } else {
                    // Resume existing session
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WalkSessionScreen(sessionId: session.id),
                      ),
                    );
                  }
                },
              ),
            ),*/
            Center(
              child: _starting
                  ? const CircularProgressIndicator()
                  : CustomButton(
                text: session == null ? '🚶 Start Walk' : '🚶 Resume Walk',
                onPressed: () async {
                  if (session == null) {
                    // Navigate to WalkSetupScreen to select start/end
                    final result = await Navigator.push<Map<String, gmaps.LatLng>>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WalkSetupScreen(),
                      ),
                    );

                    if (result != null &&
                        result.containsKey('start') &&
                        result.containsKey('end')) {
                      final startPoint = result['start']!;
                      final endPoint = result['end']!;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WalkSessionScreen(
                            startPoint: startPoint,
                            endPoint: endPoint,
                          ),
                        ),
                      );
                    }
                  } else {
                    // Resume existing session
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WalkSessionScreen(
                          startPoint: gmaps.LatLng(
                            session.path.isNotEmpty ? session.path.first.latitude : 23.8103,
                            session.path.isNotEmpty ? session.path.first.longitude : 90.4125,
                          ),
                          endPoint: gmaps.LatLng(
                            session.lastKnownLocation?.latitude ??
                                (session.path.isNotEmpty ? session.path.last.latitude : 23.8103),
                            session.lastKnownLocation?.longitude ??
                                (session.path.isNotEmpty ? session.path.last.longitude : 90.4125),
                          ),
                        ),
                      ),
                    );

                  }
                },
              ),
            ),


            const SizedBox(height: 22),

            // Active session live stats
            if (session != null) ...[
              Card(
                color: Theme.of(context).colorScheme.surfaceVariant,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Active Walk", style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text("Session ID: ${session.id}"),
                      const SizedBox(height: 8),
                      Text("Time elapsed: ${_formatDuration(_seconds)}"),
                      const SizedBox(height: 4),
                      Text("Distance: ${(_computeDistance(path) / 1000).toStringAsFixed(2)} km"),
                      if (session.motionStopped == true)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '⚠ Motion stopped detected!',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              if (session.path.isEmpty) return; // Safety check

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WalkSessionScreen(
                                    startPoint: gmaps.LatLng(
                                      session.path.first.latitude,
                                      session.path.first.longitude,
                                    ),
                                    endPoint: gmaps.LatLng(
                                      session.lastKnownLocation?.latitude ?? session.path.last.latitude,
                                      session.lastKnownLocation?.longitude ?? session.path.last.longitude,
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: const Text("View Details"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ] else
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No active walk. Hit "Start Walk" to begin.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
