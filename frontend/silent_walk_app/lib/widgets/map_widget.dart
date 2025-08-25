import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/walk_session.dart';

class MapWidget extends StatefulWidget {
  final List<LatLngPoint> path;
  final LatLngPoint? current;
  final LatLngPoint? destination;
  final Function(GoogleMapController)? onMapCreated;

  const MapWidget({
    super.key,
    required this.path,
    this.current,
    this.destination,
    this.onMapCreated,
  });

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  GoogleMapController? _controller;
  final Set<Polyline> _polylines = {};
  final Set<Marker> _markers = {};

  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updatePolylines();
    _updateMarkers();
  }

  void _updatePolylines() {
    final points = widget.path.map((p) => LatLng(p.latitude, p.longitude)).toList();
    if (points.isNotEmpty) {
      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('path'),
          points: points,
          width: 6,
          color: Colors.blue,
          jointType: JointType.round,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
        ),
      );
    }
    setState(() {});
  }

  void _updateMarkers() {
    _markers.clear();

    // Start marker
    if (widget.path.isNotEmpty) {
      final start = widget.path.first;
      _markers.add(
        Marker(
          markerId: const MarkerId('start'),
          position: LatLng(start.latitude, start.longitude),
          infoWindow: const InfoWindow(title: 'Start'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    }

    // Current marker
    if (widget.current != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: LatLng(widget.current!.latitude, widget.current!.longitude),
          infoWindow: const InfoWindow(title: 'Current'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    } else if (widget.path.isNotEmpty) {
      final last = widget.path.last;
      _markers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: LatLng(last.latitude, last.longitude),
          infoWindow: const InfoWindow(title: 'Current'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    }

    // Destination marker
    if (widget.destination != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: LatLng(widget.destination!.latitude, widget.destination!.longitude),
          infoWindow: const InfoWindow(title: 'Destination'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    LatLng initial = const LatLng(23.8103, 90.4125); // fallback Dhaka
    if (widget.path.isNotEmpty) {
      final p = widget.path.last;
      initial = LatLng(p.latitude, p.longitude);
    } else if (widget.current != null) {
      initial = LatLng(widget.current!.latitude, widget.current!.longitude);
    } else if (widget.destination != null) {
      initial = LatLng(widget.destination!.latitude, widget.destination!.longitude);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: initial, zoom: 16),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        onMapCreated: (controller) {
          _controller = controller;
          widget.onMapCreated?.call(controller);
          _updatePolylines();
          _updateMarkers();
        },
        polylines: _polylines,
        markers: _markers,
      ),
    );
  }
}
