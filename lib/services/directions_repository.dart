import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../models/directions_model.dart';
import 'package:flutter/foundation.dart';

class DirectionsService {
  final Dio _dio = Dio();

  Future<Directions> getDirections({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final originCoords = '${origin.longitude},${origin.latitude}';
      final destinationCoords = '${destination.longitude},${destination.latitude}';

      final url =
          'https://router.project-osrm.org/route/v1/driving/$originCoords;$destinationCoords?overview=full&geometries=polyline&steps=true';

      debugPrint('OSRM DirectionsService: Requesting $url');

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;

        if ((data['routes'] as List).isEmpty) {
          throw Exception('No routes found');
        }

        final route = data['routes'][0];

        final geometry = route['geometry'];
        final decodedPolyline = PolylinePoints().decodePolyline(geometry);
        final distanceMeters = route['distance'];
        final durationSeconds = route['duration'];

        final distanceKm = (distanceMeters / 1000).toStringAsFixed(1);
        final durationMin = (durationSeconds / 60).round();

        final bounds = LatLngBounds(
          northeast: destination,
          southwest: origin,
        );

        return Directions(
          bounds: bounds,
          polylinePoints: decodedPolyline,
          totalDistance: '$distanceKm km',
          totalDuration: '$durationMin min',
        );
      } else {
        throw Exception('OSRM API Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('OSRM DirectionsService: Error - $e');
      rethrow;
    }
  }
}
