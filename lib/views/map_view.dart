import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../viewmodels/map_viewmodel.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  late MapViewModel _vm;

  @override
  void initState() {
    super.initState();
    _enableHybridComposition();
    _vm = MapViewModel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestLocationPermission();
    });
  }

  void _enableHybridComposition() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final GoogleMapsFlutterPlatform mapsImplementation = GoogleMapsFlutterPlatform.instance;
      if (mapsImplementation is GoogleMapsFlutterAndroid) {
        mapsImplementation.useAndroidViewSurface = true;
      }
    }
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      await _vm.setInitialPosition();
      _vm.startLocationTracking();
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MapViewModel>.value(
      value: _vm,
      child: Consumer<MapViewModel>(
        builder: (context, vm, _) {
          final position = vm.currentPosition;
          final cameraPosition = vm.initialCameraPosition;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Live Route Tracker'),
              actions: [
                if (vm.origin != null)
                  TextButton(
                    onPressed: () => vm.animateTo(vm.origin!.position),
                    child: const Text('ORIGIN', style: TextStyle(color: Colors.white)),
                  ),
                if (vm.destination != null)
                  TextButton(
                    onPressed: () => vm.animateTo(vm.destination!.position),
                    child: const Text('DEST', style: TextStyle(color: Colors.white)),
                  ),
              ],
            ),
            body: position == null
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: cameraPosition,
                        onMapCreated: vm.setMapController,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        zoomControlsEnabled: false,
                        markers: {
                          if (vm.origin != null) vm.origin!,
                          if (vm.destination != null) vm.destination!,
                        },
                        polylines: {
                          if (vm.info != null)
                            Polyline(
                              polylineId: const PolylineId('route_polyline'),
                              color: Colors.red,
                              width: 5,
                              points: vm.info!.polylinePoints
                                  .map((e) => LatLng(e.latitude, e.longitude))
                                  .toList(),
                            ),
                          if (vm.livePath.length > 1)
                            Polyline(
                              polylineId: const PolylineId('live_polyline'),
                              color: Colors.green,
                              width: 4,
                              points: vm.livePath,
                            ),
                        },
                        onLongPress: vm.addMarker,
                      ),
                      if (vm.info != null)
                        Positioned(
                          top: 16,
                          left: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${vm.info!.totalDistance}, ${vm.info!.totalDuration}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => vm.centerMap(),
              child: const Icon(Icons.center_focus_strong),
            ),
          );
        },
      ),
    );
  }
}
