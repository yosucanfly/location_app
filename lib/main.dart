import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const LocationApp());
}

class LocationApp extends StatelessWidget {
  const LocationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Location',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00B4D8),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LocationScreen(),
    );
  }
}

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  Position? _position;
  String _statusMessage = 'Press the button to get your location.';
  bool _isLoading = false;

  // Step 5: _determinePosition() with full permission handling
  Future<Position> _determinePosition() async {
    // Check if location service is enabled on device
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable GPS.');
    }

    // Check current permission status
    LocationPermission permission = await Geolocator.checkPermission();

    // If denied, request permission from the user
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission was denied.');
      }
    }

    // If permanently denied, user must go to app settings manually
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permissions are permanently denied. '
        'Please enable them in your device settings.',
      );
    }

    // All checks passed — retrieve GPS coordinates with high accuracy
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> _getLocation() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Fetching your location...';
      _position = null;
    });

    try {
      final position = await _determinePosition();
      setState(() {
        _position = position;
        _statusMessage = 'Location retrieved successfully!';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00B4D8),
        title: const Text(
          'My Location',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Location PIN icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00B4D8).withOpacity(0.15),
                  border: Border.all(
                    color: const Color(0xFF00B4D8),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.location_on,
                  size: 64,
                  color: Color(0xFF00B4D8),
                ),
              ),

              const SizedBox(height: 40),

              // Latitude card
              _CoordinateCard(
                label: 'Latitude',
                value: _position != null
                    ? _position!.latitude.toStringAsFixed(6)
                    : 'N/A',
              ),

              const SizedBox(height: 16),

              // Longitude card
              _CoordinateCard(
                label: 'Longitude',
                value: _position != null
                    ? _position!.longitude.toStringAsFixed(6)
                    : 'N/A',
              ),

              const SizedBox(height: 16),

              // Accuracy card (bonus info)
              if (_position != null)
                _CoordinateCard(
                  label: 'Accuracy',
                  value: '± ${_position!.accuracy.toStringAsFixed(1)} m',
                  isAccuracy: true,
                ),

              const SizedBox(height: 32),

              // Status message
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 32),

              // Get Location button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _getLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00B4D8),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF00B4D8).withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.my_location),
                  label: Text(
                    _isLoading ? 'Getting Location...' : 'Get My Location',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoordinateCard extends StatelessWidget {
  final String label;
  final String value;
  final bool isAccuracy;

  const _CoordinateCard({
    required this.label,
    required this.value,
    this.isAccuracy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2A3B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAccuracy
              ? Colors.greenAccent.withOpacity(0.3)
              : const Color(0xFF00B4D8).withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: isAccuracy ? Colors.greenAccent : const Color(0xFF00B4D8),
              fontSize: 13,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          // Step 6: Display position.latitude and position.longitude
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
