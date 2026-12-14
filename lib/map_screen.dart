
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng unimasLocation = LatLng(1.4620, 110.4280);

  LatLng? userLocation;
  bool isLocating = false;
  String? locationMessage;

  Future<void> locateMe() async {
    setState(() {
      isLocating = true;
      locationMessage = null;
    });

    try {
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        setState(() {
          locationMessage = 'Please enable your location service.';
        });
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        setState(() {
          locationMessage = 'Location permission was denied.';
        });
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          locationMessage =
              'Location permission is permanently denied. Please enable it in your browser or device settings.';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      final currentPosition = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        userLocation = currentPosition;
      });

      await findNearestHotel(currentPosition);
    } catch (e) {
      if (mounted) {
        setState(() {
          locationMessage = 'Unable to get your location. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLocating = false;
        });
      }
    }
  }

  Future<void> findNearestHotel(LatLng currentPosition) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('hotels')
        .get();

    double nearestDistance = double.infinity;
    String? nearestHotel;

    for (final document in snapshot.docs) {
      final data = document.data();

      final latitude = data['latitude'];
      final longitude = data['longitude'];

      if (latitude is! num || longitude is! num) continue;

      final distance = Geolocator.distanceBetween(
        currentPosition.latitude,
        currentPosition.longitude,
        latitude.toDouble(),
        longitude.toDouble(),
      );

      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearestHotel = data['name']?.toString() ?? 'Unnamed hotel';
      }
    }

    if (!mounted) return;

    setState(() {
      locationMessage = nearestHotel == null
          ? 'No hotels with location coordinates were found.'
          : 'Nearest hotel: $nearestHotel '
              '(${(nearestDistance / 1000).toStringAsFixed(2)} km away)';
    });

    if (nearestHotel != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(locationMessage!),
          backgroundColor: const Color(0xFF244C3A),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiKey = dotenv.env['MAPTILER_API_KEY'] ?? '';

    if (apiKey.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('MapTiler API key is missing.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Nearby Hotels'),
        backgroundColor: const Color(0xFF244C3A),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: const MapOptions(
              initialCenter: unimasLocation,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=$apiKey',
                userAgentPackageName:
                    'com.example.hotel_reservation_app',
              ),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('hotels')
                    .snapshots(),
                builder: (context, snapshot) {
                  final markers = <Marker>[];

                  // FCSIT UNIMAS marker
                  markers.add(
                    Marker(
                      point: unimasLocation,
                      width: 150,
                      height: 65,
                      child: const Column(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 36,
                          ),
                          Text(
                            'FCSIT UNIMAS',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  if (snapshot.hasData) {
                    for (final document in snapshot.data!.docs) {
                      final data =
                          document.data() as Map<String, dynamic>;

                      final latitude = data['latitude'];
                      final longitude = data['longitude'];

                      if (latitude is! num ||
                          longitude is! num) {
                        continue;
                      }

                      final hotelName =
                          data['name']?.toString() ?? 'Hotel';

                      markers.add(
                        Marker(
                          point: LatLng(
                            latitude.toDouble(),
                            longitude.toDouble(),
                          ),
                          width: 130,
                          height: 75,
                          child: Column(
                            children: [
                              const Icon(
                                Icons.hotel,
                                color: Color(0xFF244C3A),
                                size: 32,
                              ),
                              Container(
                                padding: const EdgeInsets.all(4),
                                color: Colors.white,
                                child: Text(
                                  hotelName,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  }

                  if (userLocation != null) {
                    markers.add(
                      Marker(
                        point: userLocation!,
                        width: 45,
                        height: 45,
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.blue,
                          size: 32,
                        ),
                      ),
                    );
                  }

                  return MarkerLayer(markers: markers);
                },
              ),
            ],
          ),

          // Location and map controls
          Positioned(
            right: 16,
            bottom: 25,
            child: Column(
              children: [
                Tooltip(
                  message: 'Locate Me',
                  child: FloatingActionButton(
                    heroTag: 'locateMe',
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF244C3A),
                    onPressed: isLocating ? null : locateMe,
                    child: isLocating
                        ? const CircularProgressIndicator()
                        : const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),

          if (locationMessage != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 100,
              child: Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    locationMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
