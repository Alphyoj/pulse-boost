import 'package:flutter_polyline_points/flutter_polyline_points.dart';

import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; 

class Directions {
  final LatLngBounds bounds;
  final List<PointLatLng> polylinePoints;
  final String totalDistance;
  final String totalDuration;

  const Directions({
    required this.bounds,
    required this.polylinePoints,
    required this.totalDistance,
    required this.totalDuration,
  });

  factory Directions.fromMap(Map<String, dynamic> map) {
    debugPrint('Directions.fromMap: Starting parsing.');
    
    if ((map['routes'] as List).isEmpty) {
      debugPrint('Directions.fromMap: No routes found in API response.');
      return Directions(
        bounds: LatLngBounds(
          southwest: const LatLng(0, 0),
          northeast: const LatLng(0, 0),
        ),
        polylinePoints: [],
        totalDistance: '0 km',
        totalDuration: '0 min',
      );
    }

   
    final data = Map<String, dynamic>.from(map['routes'][0]);
    debugPrint('Directions.fromMap: Route data extracted.');

  
    final northeast = data['bounds']['northeast'];
    final southwest = data['bounds']['southwest'];
    final bounds = LatLngBounds(
      northeast: LatLng(northeast['lat'], northeast['lng']),
      southwest: LatLng(southwest['lat'], southwest['lng']),
    );
    debugPrint('Directions.fromMap: Bounds parsed: $bounds');

  
    String distance = '';
    String duration = '';
    if ((data['legs'] as List).isNotEmpty) {
      final leg = data['legs'][0];
      distance = leg['distance']['text'];
      duration = leg['duration']['text'];
      debugPrint('Directions.fromMap: Distance: $distance, Duration: $duration');
    } else {
      debugPrint('Directions.fromMap: No legs found in route data.');
    }

   
    final polylineOverview = data['overview_polyline'];
    if (polylineOverview != null && polylineOverview['points'] != null) {
      final decodedPoints = PolylinePoints().decodePolyline(polylineOverview['points']);
      debugPrint('Directions.fromMap: Polyline points decoded. Count: ${decodedPoints.length}');
       if (decodedPoints.isEmpty) {
        debugPrint('Directions.fromMap: Decoded polyline points are empty.');
      }
      return Directions(
        bounds: bounds,
        polylinePoints: decodedPoints,
        totalDistance: distance,
        totalDuration: duration,
      );
    } else {
      debugPrint('Directions.fromMap: Missing "overview_polyline" or "points" in response.');
      return Directions(
        bounds: bounds,
        polylinePoints: [],
        totalDistance: distance,
        totalDuration: duration,
      );
    }
  }
}