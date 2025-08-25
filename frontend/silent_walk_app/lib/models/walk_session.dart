class LatLngPoint {
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  LatLngPoint({
    required this.latitude,
    required this.longitude,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Parse JSON from backend. Accepts both {latitude, longitude} and {lat, lng}.
  factory LatLngPoint.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    final lat = json['latitude'] ?? json['lat'];
    final lng = json['longitude'] ?? json['lng'];
    final ts = json['timestamp'] ?? json['time'] ?? json['createdAt'];

    return LatLngPoint(
      latitude: parseDouble(lat),
      longitude: parseDouble(lng),
      timestamp: ts != null ? DateTime.parse(ts.toString()) : DateTime.now(),
    );
  }

  /// Send format expected by backend: { latitude, longitude, timestamp }
  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'timestamp': timestamp.toIso8601String(),
  };
}

class WalkSessionModel {
  final String id;
  final String walkerId;
  final List<String> guardianIds;
  late final bool isActive;
  final DateTime startTime;
  late final DateTime? endTime;
  LatLngPoint? lastKnownLocation;
  final List<LatLngPoint> path;
  final bool motionStopped;
  final String? notes;

  WalkSessionModel({
    required this.id,
    required this.walkerId,
    required this.guardianIds,
    required this.isActive,
    required this.startTime,
    this.endTime,
    this.lastKnownLocation,
    required this.path,
    this.motionStopped = false,
    this.notes,
  });

  /// Add a new location point (start, update, or end)
  void addPoint(LatLngPoint point) {
    path.add(point);
    lastKnownLocation = point;
  }

  /// Set starting location
  void setStartPoint(LatLngPoint start) {
    if (path.isEmpty) {
      addPoint(start);
    } else {
      path[0] = start; // overwrite if already exists
    }
  }

  /// Set ending location
  void setEndPoint(LatLngPoint end) {
    addPoint(end);
  }

  factory WalkSessionModel.fromJson(Map<String, dynamic> json) {
    // path parsing
    final path = <LatLngPoint>[];
    if (json['path'] != null && json['path'] is List) {
      for (final p in json['path']) {
        if (p is Map<String, dynamic>) {
          path.add(LatLngPoint.fromJson(p));
        } else if (p is Map) {
          path.add(LatLngPoint.fromJson(Map<String, dynamic>.from(p)));
        }
      }
    }

    // guardians
    final guardianIds = (json['guardianIds'] as List?)
        ?.map((e) => e.toString())
        .toList() ??
        [];

    // id flexibility: _id / id / sessionId
    final id =
        json['_id']?.toString() ?? json['id']?.toString() ?? json['sessionId']?.toString() ?? '';

    final walkerId = json['walkerId']?.toString() ?? '';

    return WalkSessionModel(
      id: id,
      walkerId: walkerId,
      guardianIds: guardianIds,
      isActive: json['isActive'] == true,
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime:
      json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      lastKnownLocation: json['lastKnownLocation'] != null
          ? LatLngPoint.fromJson(
          Map<String, dynamic>.from(json['lastKnownLocation']))
          : null,
      path: path,
      motionStopped: json['motionStopped'] == true,
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'walkerId': walkerId,
    'guardianIds': guardianIds,
    'isActive': isActive,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'lastKnownLocation': lastKnownLocation?.toJson(),
    'path': path.map((p) => p.toJson()).toList(),
    'motionStopped': motionStopped,
    'notes': notes,
  };
}
