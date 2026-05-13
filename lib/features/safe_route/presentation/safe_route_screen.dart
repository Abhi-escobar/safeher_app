import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/services/location_service.dart';
import '../../../shared/widgets/safeher_app_bar.dart';
import '../../../shared/widgets/sos_floating_button.dart';

class SafeRouteScreen extends ConsumerStatefulWidget {
  const SafeRouteScreen({super.key});

  @override
  ConsumerState<SafeRouteScreen> createState() => _SafeRouteScreenState();
}

class _SafeRouteScreenState extends ConsumerState<SafeRouteScreen> {
  GoogleMapController? _mapCtrl;
  LatLng _currentLocation = const LatLng(
    AppConstants.defaultLat,
    AppConstants.defaultLng,
  );
  int _selectedRouteIndex = 0;
  final LocationService _locService = LocationService();
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  final List<Map<String, dynamic>> _routes = [
    {
      'title': 'Maximum Safety Route',
      'subtitle': 'Bypasses dark zones, routed via 2 Police Stations',
      'score': 95,
      'eta': '28 mins',
      'distance': '6.2 km',
      'color': AppConstants.safeGreen,
    },
    {
      'title': 'Well-Lit Main Roads',
      'subtitle': 'Follows primary arterial roads with high activity',
      'score': 82,
      'eta': '24 mins',
      'distance': '5.8 km',
      'color': AppConstants.safeGreen,
    },
    {
      'title': 'Fastest/Shortest Route',
      'subtitle': '⚠️ Passes through a medium risk low-light shortcut',
      'score': 62,
      'eta': '18 mins',
      'distance': '4.5 km',
      'color': AppConstants.warningOrange,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initLocationAndMap();
  }

  Future<void> _initLocationAndMap() async {
    final pos = await _locService.getCurrentPosition();
    if (pos != null && mounted) {
      setState(() {
        _currentLocation = LatLng(pos.latitude, pos.longitude);
      });
      _mapCtrl?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLocation, 14.0),
      );
    }
    _buildMapOverlays();
  }

  void _buildMapOverlays() {
    _markers.clear();
    _polylines.clear();

    // User marker
    _markers.add(
      Marker(
        markerId: const MarkerId('user_loc'),
        position: _currentLocation,
        infoWindow: const InfoWindow(title: 'You are here'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
      ),
    );

    // Police stations markers
    for (var i = 0; i < AppConstants.policeStations.length; i++) {
      final ps = AppConstants.policeStations[i];
      _markers.add(
        Marker(
          markerId: MarkerId('ps_$i'),
          position: LatLng(ps['lat'] as double, ps['lng'] as double),
          infoWindow: InfoWindow(title: ps['name'] as String),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    }

    // Destination mock
    final dest = LatLng(_currentLocation.latitude + 0.03, _currentLocation.longitude + 0.02);
    _markers.add(
      Marker(
        markerId: const MarkerId('dest'),
        position: dest,
        infoWindow: const InfoWindow(title: 'Safe Destination'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    );

    // Mock polyline points for selected route
    List<LatLng> points;
    Color polyColor;

    if (_selectedRouteIndex == 0) {
      // Bypasses to police station
      points = [
        _currentLocation,
        LatLng(_currentLocation.latitude + 0.015, _currentLocation.longitude + 0.005),
        LatLng(AppConstants.policeStations[0]['lat'] as double, AppConstants.policeStations[0]['lng'] as double),
        dest,
      ];
      polyColor = AppConstants.safeGreen;
    } else if (_selectedRouteIndex == 1) {
      points = [
        _currentLocation,
        LatLng(_currentLocation.latitude + 0.01, _currentLocation.longitude + 0.015),
        dest,
      ];
      polyColor = AppConstants.safeGreen;
    } else {
      // Direct line
      points = [_currentLocation, dest];
      polyColor = AppConstants.warningOrange;
    }

    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route_line'),
        points: points,
        color: polyColor,
        width: 6,
        jointType: JointType.round,
      ),
    );

    if (mounted) setState(() {});
  }

  void _selectRoute(int index) {
    setState(() {
      _selectedRouteIndex = index;
    });
    _buildMapOverlays();
  }

  Widget _buildRouteOptionCard(int index, Map<String, dynamic> route) {
    final isSelected = _selectedRouteIndex == index;
    final score = route['score'] as int;

    return GestureDetector(
      onTap: () => _selectRoute(index),
      child: AnimatedContainer(
        duration: AppConstants.animFast,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFBF9FF) : Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(
            color: isSelected ? AppConstants.primary : Colors.grey.shade100,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppConstants.primary.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            // Safety Score Ringbadge
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: route['color'].withOpacity(0.12),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$score',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: route['color'],
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'SCORE',
                      style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          route['title'] as String,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: const Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      Text(
                        route['eta'] as String,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppConstants.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    route['subtitle'] as String,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.grey.shade600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: const SafeHerAppBar(title: 'Smart Safe Navigation'),
      body: Stack(
        children: [
          // Upper area: Google Map
          Column(
            children: [
              Expanded(
                flex: 5,
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation,
                    zoom: AppConstants.defaultZoom,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  markers: _markers,
                  polylines: _polylines,
                  onMapCreated: (ctrl) => _mapCtrl = ctrl,
                ),
              ),
              // Reserve lower space for sliding sheet list
              const Expanded(flex: 6, child: SizedBox.shrink()),
            ],
          ),

          // Top floating switch overlay for Night mode routing override
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.mode_night_rounded, color: AppConstants.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Night-Mode Priority Routing',
                      style: AppTextStyles.labelMedium.copyWith(color: const Color(0xFF1A1A2E)),
                    ),
                  ),
                  Switch(
                    value: settings.nightModeRouting,
                    activeColor: AppConstants.primary,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setNightMode(val);
                      // Force map line updates to simulate logic swap
                      _buildMapOverlays();
                    },
                  ),
                ],
              ),
            ),
          ),

          // Bottom Route Selector Panel
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.52,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 24,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handlebar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Available Safe Routes',
                    style: AppTextStyles.headlineMedium.copyWith(color: const Color(0xFF1A1A2E)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scores calculated based on crime heatmaps & active streetlighting',
                    style: AppTextStyles.bodySmall.copyWith(color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 16),

                  // Route cards list
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: _routes.length,
                      itemBuilder: (_, i) => _buildRouteOptionCard(i, _routes[i]),
                    ),
                  ),

                  // Start navigation action button
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('🧭 Navigating via ${_routes[_selectedRouteIndex]['title']}'),
                            backgroundColor: AppConstants.primaryDark,
                          ),
                        );
                      },
                      icon: const Icon(Icons.navigation_rounded),
                      label: const Text('START SECURE NAVIGATION'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating pulsing SOS button overlaid
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).size.height * 0.54,
            child: SosFloatingButton(
              onTap: () => Navigator.of(context).pushNamed('/sos-call'),
            ),
          ),
        ],
      ),
    );
  }
}
