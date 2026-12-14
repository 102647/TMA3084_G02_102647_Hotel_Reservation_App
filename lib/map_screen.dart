import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  static const LatLng _fcsit = LatLng(1.46829, 110.42905);

  LatLng? _userLocation;
  String? _permissionMessage;

  Future<void> _locateMe(List<HotelLocation> hotels) async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        setState(() {
          _permissionMessage = 'Please enable your device location service.';
        });
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _permissionMessage =
              'Location permission denied. Please allow location access.';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      final current = LatLng(position.latitude, position.longitude);

      setState(() {
        _userLocation = current;
        _permissionMessage = null;
      });

      _mapController.move(current, 15);

      if (hotels.isNotEmpty) {
        HotelLocation? nearest;
        double shortestDistance = double.infinity;

        for (final hotel in hotels) {
          final distance = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            hotel.latitude,
            hotel.longitude,
          );

          if (distance < shortestDistance) {
            shortestDistance = distance;
            nearest = hotel;
          }
        }

        if (nearest != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Nearest hotel: ${nearest.name} '
                '(${(shortestDistance / 1000).toStringAsFixed(2)} km away)',
              ),
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hotel locations found.')),
        );
      }
    } catch (e) {
      setState(() {
        _permissionMessage = 'Unable to get your location.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Locations'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load hotels.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final hotels = snapshot.data!.docs.map((doc) {
            final data = doc.data();

            return HotelLocation(
              name: data['name'] ?? data['hotelName'] ?? 'Hotel',
              latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
              longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
            );
          }).where((hotel) =>
              hotel.latitude != 0 && hotel.longitude != 0).toList();

          final markers = <Marker>[
            Marker(
              point: _fcsit,
              width: 110,
              height: 65,
              child: const Tooltip(
                message: 'FCSIT, UNIMAS',
                child: Icon(
                  Icons.location_pin,
                  color: Colors.blue,
                  size: 42,
                ),
              ),
            ),
            ...hotels.map(
              (hotel) => Marker(
                point: LatLng(hotel.latitude, hotel.longitude),
                width: 120,
                height: 65,
                child: Tooltip(
                  message: hotel.name,
                  child: const Icon(
                    Icons.hotel,
                    color: Colors.red,
                    size: 38,
                  ),
                ),
              ),
            ),
            if (_userLocation != null)
              Marker(
                point: _userLocation!,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                  size: 35,
                ),
              ),
          ];

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _fcsit,
                  initialZoom: 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),

              Positioned(
                right: 12,
                top: 12,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'zoomIn',
                      tooltip: 'Zoom in',
                      onPressed: () {
                        _mapController.move(
                          _mapController.camera.center,
                          _mapController.camera.zoom + 1,
                        );
                      },
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'zoomOut',
                      tooltip: 'Zoom out',
                      onPressed: () {
                        _mapController.move(
                          _mapController.camera.center,
                          _mapController.camera.zoom - 1,
                        );
                      },
                      child: const Icon(Icons.remove),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'locate',
                      tooltip: 'Locate me',
                      onPressed: () => _locateMe(hotels),
                      child: const Icon(Icons.my_location),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'reset',
                      tooltip: 'Back to FCSIT',
                      onPressed: () => _mapController.move(_fcsit, 15),
                      child: const Icon(Icons.school),
                    ),
                  ],
                ),
              ),

              if (_permissionMessage != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 35,
                  child: Card(
                    color: Colors.orange.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _permissionMessage!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),

              const Positioned(
                left: 8,
                bottom: 5,
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(
                    backgroundColor: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class HotelLocation {
  final String name;
  final double latitude;
  final double longitude;

  HotelLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}
