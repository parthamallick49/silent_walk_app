import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:osm_nominatim/osm_nominatim.dart';
import 'package:silent_walk_app/screens/walk_session_screen.dart';

import '../models/NominatimPlace.dart' show NominatimPlace;

class WalkSetupScreen extends StatefulWidget {
  const WalkSetupScreen({Key? key}) : super(key: key);

  @override
  State<WalkSetupScreen> createState() => _WalkSetupScreenState();
}

class _WalkSetupScreenState extends State<WalkSetupScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<NominatimPlace> _predictions = [];
  gmaps.GoogleMapController? _mapController;
  gmaps.LatLng? _startPoint;
  gmaps.LatLng? _endPoint;
  final Set<gmaps.Marker> _markers = {};
  final Set<gmaps.Polyline> _polylines = {};

  /// Search places using OSM Nominatim
  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) {
      setState(() => _predictions.clear());
      return;
    }

    final nominatim = Nominatim(
      userAgent: 'com.ppmdev.silent_walk_app/1.0 (parthamallick.cs@gmail.com)',
    );

    try {
      final results = await nominatim.searchByName(
        query: query,
        limit: 5,
        addressDetails: true,
        countryCodes: ['bd'], // restrict to Bangladesh
      );

      setState(() {
        _predictions
          ..clear()
          ..addAll(
            results.map((e) => NominatimPlace(
              displayName: e.displayName ?? '',
              lat: e.lat ?? 0,
              lon: e.lon ?? 0,
            )),
          );
      });
    } catch (e) {
      debugPrint("OSM Search Error: $e");
    }
  }

  /// Select a place from predictions
  Future<void> _selectPlace(NominatimPlace place) async {
    _endPoint = gmaps.LatLng(place.lat, place.lon);

    // Remove old marker and add new
    _markers.removeWhere((m) => m.markerId.value == 'end');
    _markers.add(gmaps.Marker(
      markerId: const gmaps.MarkerId('end'),
      position: _endPoint!,
      infoWindow: gmaps.InfoWindow(title: place.displayName),
      icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
        gmaps.BitmapDescriptor.hueRed,
      ),
    ));

    // Draw polyline
    _drawPolyline();

    // Move camera
    _mapController?.animateCamera(gmaps.CameraUpdate.newLatLng(_endPoint!));

    // Clear predictions + search box
    setState(() => _predictions.clear());
    _searchController.clear();
  }

  /// Draw polyline between start and end (dummy straight line for now)
  void _drawPolyline() {
    if (_startPoint == null || _endPoint == null) return;

    _polylines.clear();
    _polylines.add(gmaps.Polyline(
      polylineId: const gmaps.PolylineId('route'),
      points: [_startPoint!, _endPoint!],
      color: Colors.blue,
      width: 4,
    ));
  }

  Future<void> _startWalk() async {
    if (_startPoint == null || _endPoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select both start and end points")),
      );
      return;
    }

    // Here you can call your backend / walk provider to start the session
    // Example: using WalkProvider (if you have it)
    // final walkProvider = Provider.of<WalkProvider>(context, listen: false);
    // final success = await walkProvider.startWalk(
    //    startPoint: {"latitude": _startPoint!.latitude, "longitude": _startPoint!.longitude},
    //    endPoint: {"latitude": _endPoint!.latitude, "longitude": _endPoint!.longitude},
    // );

    // For now, let's assume starting is always successful
    final success = true;

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => WalkSessionScreen(
            startPoint: _startPoint!,
            endPoint: _endPoint!,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to start walk")),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          gmaps.GoogleMap(
            initialCameraPosition: const gmaps.CameraPosition(
              target: gmaps.LatLng(23.8103, 90.4125), // Dhaka
              zoom: 12,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: _markers,
            polylines: _polylines,
            onTap: (pos) {
              // Set start point on tap
              setState(() {
                _startPoint = pos;
                _markers.add(gmaps.Marker(
                  markerId: const gmaps.MarkerId('start'),
                  position: pos,
                  infoWindow: const gmaps.InfoWindow(title: 'Start'),
                  icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
                    gmaps.BitmapDescriptor.hueGreen,
                  ),
                ));
              });
            },
          ),

          // 🔍 Search bar + predictions
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search destination...",
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _searchPlaces(_searchController.text),
                    ),
                  ),
                  onChanged: _searchPlaces,   // live search ✅
                  onSubmitted: _searchPlaces, // enter key ✅
                ),

                if (_predictions.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(
                      maxHeight: 200, // prevent overflow ✅
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _predictions.length,
                      itemBuilder: (context, index) {
                        final p = _predictions[index];
                        return ListTile(
                          title: Text(p.displayName),
                          onTap: () => _selectPlace(p),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          // Positioned at bottom
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _startWalk,
              child: const Text("Start Walk"),
            ),
          ),

        ],
      ),
    );
  }
}
