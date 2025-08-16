import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/directions_model.dart';
import '../services/directions_repository.dart';

class MapViewModel extends ChangeNotifier {
  GoogleMapController? _mapController;
  Marker? origin;
  Marker? destination;
  Directions? info;

  final DirectionsService _service = DirectionsService();
  bool _mapInitialized = false;

  List<LatLng> livePath = [];
  StreamSubscription<Position>? _positionStream;
  Position? _currentPosition;

  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(37.773972, -122.431297), 
    zoom: 11.5,
  );

  GoogleMapController? get mapController => _mapController;
  Position? get currentPosition => _currentPosition;
  CameraPosition get initialCameraPosition => _initialCameraPosition;

  void setMapController(GoogleMapController controller) {
    if (!_mapInitialized) {
      _mapController = controller;
      _mapInitialized = true;
      notifyListeners();
    }
  }

  Future<void> addMarker(LatLng pos) async {
    if (origin == null || (origin != null && destination != null)) {
      origin = Marker(
        markerId: const MarkerId('origin'),
        infoWindow: const InfoWindow(title: 'Origin'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        position: pos,
      );
      destination = null;
      info = null;
    } else {
      destination = Marker(
        markerId: const MarkerId('destination'),
        infoWindow: const InfoWindow(title: 'Destination'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        position: pos,
      );

      if (origin != null && destination != null) {
        info = await _service.getDirections(
          origin: origin!.position,
          destination: destination!.position,
        );
        _mapController?.animateCamera(
          CameraUpdate.newLatLngBounds(info!.bounds, 100.0),
        );
      }
    }
    notifyListeners();
  }

  void animateTo(LatLng position) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 14.5),
      ),
    );
  }

  void centerMap() {
    if (origin != null && destination != null && info != null) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(info!.bounds, 100.0),
      );
    } else if (origin != null) {
      animateTo(origin!.position);
    } else if (_currentPosition != null) {
      animateTo(LatLng(_currentPosition!.latitude, _currentPosition!.longitude));
    }
  }

  void startLocationTracking() {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      _currentPosition = position;
      final currentLatLng = LatLng(position.latitude, position.longitude);
      livePath.add(currentLatLng);
      _mapController?.animateCamera(CameraUpdate.newLatLng(currentLatLng));
      notifyListeners();
    });
  }

  void stopLocationTracking() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  void disposeController() {
    _mapController?.dispose();
    _mapController = null;
    _mapInitialized = false;
    stopLocationTracking();
    notifyListeners();
  }


  Future<void> setInitialPosition() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        await Geolocator.requestPermission();
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      _currentPosition = position;

      _initialCameraPosition = CameraPosition(
        target: LatLng(position.latitude, position.longitude),
        zoom: 14.5,
      );

      notifyListeners();
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  @override
  void dispose() {
    stopLocationTracking();
    super.dispose();
  }
}
