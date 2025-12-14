// Custom LocationPoint class to replace GeoPoint
class LocationPoint {
  final double x;
  final double y;

  LocationPoint(this.x, this.y);

  @override
  String toString() => 'LocationPoint(x: $x, y: $y)';
}

class Bus {
  final String id;
  final String busNumber;
  final String route;
  final String driverName;
  final String driverPhone;
  final int capacity;
  final int currentPassengers;
  final String status; // active, maintenance, inactive
  final LocationPoint?
  currentLocation; // Using custom LocationPoint instead of GeoPoint
  final DateTime createdAt;
  final DateTime updatedAt;

  Bus({
    required this.id,
    required this.busNumber,
    required this.route,
    required this.driverName,
    required this.driverPhone,
    required this.capacity,
    required this.currentPassengers,
    required this.status,
    this.currentLocation,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Bus.fromMap(Map<String, dynamic> map, String id) {
    return Bus(
      id: id,
      busNumber: map['busNumber'] ?? '',
      route: map['route'] ?? '',
      driverName: map['driverName'] ?? '',
      driverPhone: map['driverPhone'] ?? '',
      capacity: map['capacity'] ?? 0,
      currentPassengers: map['currentPassengers'] ?? 0,
      status: map['status'] ?? 'active',
      currentLocation: map['currentLocation'] != null
          ? LocationPoint(
              (map['currentLocation']['latitude'] as num?)?.toDouble() ?? 0.0,
              (map['currentLocation']['longitude'] as num?)?.toDouble() ?? 0.0,
            )
          : null,
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        map['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'busNumber': busNumber,
      'route': route,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'capacity': capacity,
      'currentPassengers': currentPassengers,
      'status': status,
      'currentLocation': currentLocation != null
          ? {'latitude': currentLocation!.x, 'longitude': currentLocation!.y}
          : null,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Bus copyWith({
    String? id,
    String? busNumber,
    String? route,
    String? driverName,
    String? driverPhone,
    int? capacity,
    int? currentPassengers,
    String? status,
    LocationPoint? currentLocation,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Bus(
      id: id ?? this.id,
      busNumber: busNumber ?? this.busNumber,
      route: route ?? this.route,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      capacity: capacity ?? this.capacity,
      currentPassengers: currentPassengers ?? this.currentPassengers,
      status: status ?? this.status,
      currentLocation: currentLocation ?? this.currentLocation,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Route {
  final String id;
  final String name;
  final String startLocation;
  final String endLocation;
  final List<RouteStop> stops;
  final double distance;
  final int estimatedTime; // in minutes
  final DateTime createdAt;
  final DateTime updatedAt;

  Route({
    required this.id,
    required this.name,
    required this.startLocation,
    required this.endLocation,
    required this.stops,
    required this.distance,
    required this.estimatedTime,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Route.fromMap(Map<String, dynamic> map, String id) {
    List<RouteStop> stopsList = [];
    if (map['stops'] != null) {
      stopsList = (map['stops'] as List)
          .map((stop) => RouteStop.fromMap(stop as Map<String, dynamic>))
          .toList();
    }

    return Route(
      id: id,
      name: map['name'] ?? '',
      startLocation: map['startLocation'] ?? '',
      endLocation: map['endLocation'] ?? '',
      stops: stopsList,
      distance: (map['distance'] as num?)?.toDouble() ?? 0.0,
      estimatedTime: map['estimatedTime'] ?? 0,
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        map['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'startLocation': startLocation,
      'endLocation': endLocation,
      'stops': stops.map((stop) => stop.toMap()).toList(),
      'distance': distance,
      'estimatedTime': estimatedTime,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class RouteStop {
  final String name;
  final LocationPoint
  location; // Using custom LocationPoint instead of GeoPoint
  final int sequence;
  final String arrivalTime; // format: "HH:mm"

  RouteStop({
    required this.name,
    required this.location,
    required this.sequence,
    required this.arrivalTime,
  });

  factory RouteStop.fromMap(Map<String, dynamic> map) {
    return RouteStop(
      name: map['name'] ?? '',
      location: LocationPoint(
        (map['location']['latitude'] as num?)?.toDouble() ?? 0.0,
        (map['location']['longitude'] as num?)?.toDouble() ?? 0.0,
      ),
      sequence: map['sequence'] ?? 0,
      arrivalTime: map['arrivalTime'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': {'latitude': location.x, 'longitude': location.y},
      'sequence': sequence,
      'arrivalTime': arrivalTime,
    };
  }
}
