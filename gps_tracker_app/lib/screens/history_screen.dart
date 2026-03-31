import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/user_model.dart';
import '../models/location_model.dart';
import '../services/api_service.dart';
import '../widgets/map_widget.dart';

class HistoryScreen extends StatefulWidget {
  final UserModel user;

  const HistoryScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<LocationModel> history = [];
  bool isLoading = true;
  String? errorMessage;
  int limit = 50;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final data = await ApiService.getHistory(
        deviceId: widget.user.deviceId,
        limit: limit,
      );

      if (data != null) {
        final locationList =
            data.map((json) => LocationModel.fromJson(json)).toList();
        setState(() {
          history = locationList;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load history';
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
    // Convert history to route points
    List<LatLng> routePoints =
        history.map((loc) => LatLng(loc.latitude, loc.longitude)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.user.name} - History'),
            Text(
              'Device: ${widget.user.deviceId}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadHistory,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : history.isEmpty
                  ? const Center(child: Text('No history available'))
                  : Column(
                      children: [
                        Expanded(
                          child: MapWidget(
                            latitude: history.first.latitude,
                            longitude: history.first.longitude,
                            routePoints: routePoints,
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
                                'Track History (${history.length} points)',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _loadHistory,
                                  child: const Text('Refresh History'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: history.length,
                            itemBuilder: (context, index) {
                              final location = history[index];
                              return ListTile(
                                leading: Text('${index + 1}'),
                                title: Text(
                                  '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Speed: ${location.speed.toStringAsFixed(2)} km/h',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    Text(
                                      location.timestamp.toString(),
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}
