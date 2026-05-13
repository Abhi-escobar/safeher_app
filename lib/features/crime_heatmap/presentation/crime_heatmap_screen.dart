import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/services/location_service.dart';
import '../../../shared/widgets/safeher_app_bar.dart';
import '../../../shared/widgets/sos_floating_button.dart';

class CrimeHeatmapScreen extends ConsumerStatefulWidget {
  const CrimeHeatmapScreen({super.key});

  @override
  ConsumerState<CrimeHeatmapScreen> createState() => _CrimeHeatmapScreenState();
}

class _CrimeHeatmapScreenState extends ConsumerState<CrimeHeatmapScreen> {
  GoogleMapController? _mapCtrl;
  LatLng _currentLocation = const LatLng(
    AppConstants.defaultLat,
    AppConstants.defaultLng,
  );
  final LocationService _locService = LocationService();
  final Set<Circle> _circles = {};
  bool _isInUnsafeZone = false;

  // Custom reported incident markers locally tracked
  final Set<Marker> _incidentMarkers = {};
  int _reportCount = 12;

  @override
  void initState() {
    super.initState();
    _initLocationAndOverlays();
  }

  Future<void> _initLocationAndOverlays() async {
    _buildHeatmapCircles();

    final pos = await _locService.getCurrentPosition();
    if (pos != null && mounted) {
      setState(() {
        _currentLocation = LatLng(pos.latitude, pos.longitude);
        _checkIfInsideUnsafeZone();
      });
      _mapCtrl?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLocation, 13.5),
      );
    }
  }

  void _buildHeatmapCircles() {
    _circles.clear();
    for (var i = 0; i < AppConstants.heatmapZones.length; i++) {
      final zone = AppConstants.heatmapZones[i];
      final level = zone['level'] as String;
      Color fillColor;
      Color strokeColor;

      if (level == 'high') {
        fillColor = const Color(0x4DFF3B30); // 30% red
        strokeColor = AppConstants.emergencyRed;
      } else if (level == 'medium') {
        fillColor = const Color(0x4DFF9500); // 30% orange
        strokeColor = AppConstants.warningOrange;
      } else {
        fillColor = const Color(0x3334C759); // 20% green
        strokeColor = AppConstants.safeGreen;
      }

      _circles.add(
        Circle(
          circleId: CircleId('zone_$i'),
          center: LatLng(zone['lat'] as double, zone['lng'] as double),
          radius: zone['radius'] as double,
          fillColor: fillColor,
          strokeColor: strokeColor,
          strokeWidth: 2,
        ),
      );
    }

    // Add mock initial reported markers
    _incidentMarkers.add(
      Marker(
        markerId: const MarkerId('inc_1'),
        position: const LatLng(12.9680, 77.5800),
        infoWindow: const InfoWindow(title: 'Harassment reported', snippet: 'Yesterday'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
    );

    if (mounted) setState(() {});
  }

  void _checkIfInsideUnsafeZone() {
    // Basic radius test against high risk points
    for (final zone in AppConstants.heatmapZones) {
      if (zone['level'] == 'high') {
        final dist = _locService.distanceBetween(
          startLat: _currentLocation.latitude,
          startLng: _currentLocation.longitude,
          endLat: zone['lat'] as double,
          endLng: zone['lng'] as double,
        );
        if (dist <= (zone['radius'] as double)) {
          _isInUnsafeZone = true;
          return;
        }
      }
    }
    _isInUnsafeZone = false;
  }

  void _reportAnonymousIncident() {
    // Show custom report modal bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Report Safety Incident',
              style: AppTextStyles.headlineMedium.copyWith(color: const Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 8),
            Text(
              'Your report will instantly pin anonymously onto the live community heatmap to warn others nearby.',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Incident Category'),
              value: 'Stalking / Harassment',
              items: const [
                DropdownMenuItem(value: 'Stalking / Harassment', child: Text('Stalking / Harassment')),
                DropdownMenuItem(value: 'Poor Streetlighting', child: Text('Poor Streetlighting')),
                DropdownMenuItem(value: 'Suspicious Activity', child: Text('Suspicious Activity')),
                DropdownMenuItem(value: 'Unsafe Group Gathering', child: Text('Unsafe Group Gathering')),
              ],
              onChanged: (_) {},
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Additional Details (Optional)',
                hintText: 'e.g. Near bus stop, empty road',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _reportCount++;
                  // Drop a marker near user
                  _incidentMarkers.add(
                    Marker(
                      markerId: MarkerId('rep_$_reportCount'),
                      position: LatLng(_currentLocation.latitude + 0.002, _currentLocation.longitude - 0.002),
                      infoWindow: const InfoWindow(title: 'Community Report', snippet: 'Just now'),
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                    ),
                  );
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('📍 Anonymous incident reported! Heatmap updated.'),
                    backgroundColor: AppConstants.safeGreen,
                  ),
                );
              },
              child: const Text('SUBMIT ANONYMOUS REPORT'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SafeHerAppBar(title: 'Live Crime Heatmap'),
      body: Stack(
        children: [
          // Google Map container
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentLocation,
              zoom: AppConstants.defaultZoom,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            circles: _circles,
            markers: _incidentMarkers,
            onMapCreated: (ctrl) => _mapCtrl = ctrl,
          ),

          // Zone Alert Top Banner overlay
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: AnimatedContainer(
              duration: AppConstants.animMedium,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: _isInUnsafeZone
                    ? AppGradients.emergencyRed
                    : AppGradients.safeGreen,
                borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    _isInUnsafeZone ? Icons.warning_rounded : Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isInUnsafeZone ? 'HIGH RISK ZONE ALERT' : 'SECURE ZONE STATUS',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: Colors.white,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isInUnsafeZone
                              ? 'Historical crime reported nearby. Keep quick actions ready.'
                              : 'Area well-lit and secure. Low risk probability.',
                          style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Quick Stat Sheet Overlay
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A000000), blurRadius: 20, offset: Offset(0, 8)),
                ],
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('High Risk', '2 zones', AppConstants.emergencyRed),
                      Container(width: 1, height: 30, color: Colors.grey.shade200),
                      _buildStatItem('Reports', '$_reportCount live', AppConstants.warningOrange),
                      Container(width: 1, height: 30, color: Colors.grey.shade200),
                      _buildStatItem('Police', '3 posts', AppConstants.safeGreen),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _reportAnonymousIncident,
                      icon: const Icon(Icons.add_alert_rounded, size: 18),
                      label: const Text('REPORT INCIDENT ANONYMOUSLY'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Hovering SOS FAB above the card
          Positioned(
            right: 16,
            bottom: 180,
            child: SosFloatingButton(
              onTap: () => Navigator.of(context).pushNamed('/sos-call'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTextStyles.labelLarge.copyWith(color: color, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
