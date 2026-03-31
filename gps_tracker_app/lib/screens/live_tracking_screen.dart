import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/user_model.dart';
import '../models/location_model.dart';
import '../services/api_service.dart';
import '../widgets/map_widget.dart';

class LiveTrackingScreen extends StatefulWidget {
  final UserModel user;

  const LiveTrackingScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  LocationModel? currentLocation;
  bool isLoading = true;
  String? errorMessage;
  late Future<void> _updateFuture;

  @override
  void initState() {
    super.initState();
    _updateFuture = _loadLiveLocation();
    // Refresh every 5 seconds
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _loadLiveLocation().then((_) {
          _startAutoRefresh();
        });
      }
    });
  }

  Future<void> _loadLiveLocation() async {
    try {
      final data = await ApiService.getLiveLocation(widget.user.deviceId);
      if (data != null) {
        final location = LocationModel.fromJson(data);
        setState(() {
          currentLocation = location;
          isLoading = false;
          errorMessage = null;
        });
      } else {
        setState(() {
          errorMessage = 'No location data available';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.user.name),
            Text(
              'Device: ${widget.user.deviceId}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: isLoading && currentLocation == null
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null && currentLocation == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadLiveLocation,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : currentLocation == null
                  ? const Center(child: Text('No location data'))
                  : Column(
                      children: [
                        Expanded(
                          child: MapWidget(
                            latitude: currentLocation!.latitude,
                            longitude: currentLocation!.longitude,
                            deviceName: widget.user.name,
                          ),
                        ),
                        Container(
                          color: Colors.grey[100],
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Location',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Latitude: ${currentLocation!.latitude.toStringAsFixed(6)}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      Text(
                                        'Longitude: ${currentLocation!.longitude.toStringAsFixed(6)}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Speed: ${currentLocation!.speed.toStringAsFixed(2)} km/h',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      Text(
                                        'Updated: ${currentLocation!.timestamp.toString().substring(11, 19)}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _loadLiveLocation,
                                  child: const Text('Refresh Now'),
                                ),
                              ),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/history',
                                      arguments: widget.user,
                                    );
                                  },
                                  icon: const Icon(Icons.history),
                                  label: const Text('View History'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }
}
