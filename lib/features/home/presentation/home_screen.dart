import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/services/sos_service.dart';
import '../../../shared/widgets/connectivity_banner.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  int _batteryLevel = 100;
  bool _isLongPressingSos = false;
  Timer? _sosTimer;
  int _sosCountdown = 3;

  // Pulse animations for the SOS button
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    // Fetch initial battery
    ref.read(sosServiceProvider).getBatteryLevel().then((val) {
      if (mounted && val > 0) {
        setState(() => _batteryLevel = val);
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _sosTimer?.cancel();
    super.dispose();
  }

  void _startSosCountdown() {
    setState(() {
      _isLongPressingSos = true;
      _sosCountdown = 3;
    });
    _sosTimer?.cancel();
    _sosTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sosCountdown <= 1) {
        timer.cancel();
        if (mounted) {
          setState(() => _isLongPressingSos = false);
          context.push('/sos-call');
        }
      } else {
        if (mounted) {
          setState(() => _sosCountdown--);
        }
      }
    });
  }

  void _cancelSosCountdown() {
    _sosTimer?.cancel();
    if (mounted) {
      setState(() => _isLongPressingSos = false);
    }
  }

  Widget _buildStatusChips() {
    return Row(
      children: [
        // Battery Chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _batteryLevel > 20
                    ? Icons.battery_charging_full_rounded
                    : Icons.battery_alert_rounded,
                color: _batteryLevel > 20
                    ? AppConstants.safeGreen
                    : AppConstants.emergencyRed,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                '$_batteryLevel%',
                style: AppTextStyles.labelMedium.copyWith(
                  color: const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // GPS Chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.my_location_rounded,
                color: AppConstants.primaryLight,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'GPS Active',
                style: AppTextStyles.labelMedium.copyWith(
                  color: const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGreetingCard(String userName) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, dd MMM').format(now);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.primaryVertical,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateStr,
            style: AppTextStyles.labelMedium.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Stay Safe,\n$userName 👋',
            style: AppTextStyles.headlineLarge.copyWith(
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatusChips(),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.grey.shade500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSosHeroButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => context.push('/sos-call'),
          onLongPressStart: (_) => _startSosCountdown(),
          onLongPressEnd: (_) => _cancelSosCountdown(),
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Transform.scale(
              scale: _isLongPressingSos ? 0.95 : _pulseAnim.value,
              child: Container(
                width: AppConstants.sosBtnSize,
                height: AppConstants.sosBtnSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.emergencyRedRadial,
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.emergencyRed.withOpacity(0.5),
                      blurRadius: 35,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: _isLongPressingSos
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_sosCountdown',
                              style: AppTextStyles.countdownTimer.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Release to Cancel',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.touch_app_rounded,
                              color: Colors.white,
                              size: 44,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'SOS',
                              style: AppTextStyles.sosBtnLabel,
                            ),
                            Text(
                              'TAP OR HOLD',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: Colors.white.withOpacity(0.8),
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(userNameProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ConnectivityBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  children: [
                    _buildGreetingCard(userName),
                    const SizedBox(height: 36),
                    _buildSosHeroButton(),
                    const SizedBox(height: 36),
                    // Quick Actions Section
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Quick Protections',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: const Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.3,
                      children: [
                        _buildQuickActionCard(
                          title: 'Loud Alarm',
                          subtitle: 'Police siren + Strobe',
                          icon: Icons.notifications_active_rounded,
                          color: AppConstants.emergencyRed,
                          onTap: () => context.push('/alarm'),
                        ),
                        _buildQuickActionCard(
                          title: 'Fake Call',
                          subtitle: 'Realistic audio disguise',
                          icon: Icons.phone_in_talk_rounded,
                          color: AppConstants.safeGreen,
                          onTap: () => context.push('/fake-call'),
                        ),
                        _buildQuickActionCard(
                          title: 'Safe Route',
                          subtitle: 'Avoid dark & unsafe roads',
                          icon: Icons.alt_route_rounded,
                          color: AppConstants.warningOrange,
                          onTap: () => context.push('/safe-route'),
                        ),
                        _buildQuickActionCard(
                          title: 'SMS SOS',
                          subtitle: 'Offline location blast',
                          icon: Icons.sms_failed_rounded,
                          color: AppConstants.primaryLight,
                          onTap: () => context.push('/sos-sms'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (i) {
          switch (i) {
            case 1:
              context.push('/heatmap');
              break;
            case 2:
              context.push('/store');
              break;
            case 3:
              context.push('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_filled),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Heatmap',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_mall_outlined),
            selectedIcon: Icon(Icons.local_mall_rounded),
            label: 'Store',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
