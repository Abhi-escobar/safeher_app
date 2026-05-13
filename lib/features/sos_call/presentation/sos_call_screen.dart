import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../../shared/models/trusted_contact.dart';
import '../../../shared/services/sos_service.dart';
import '../../../shared/widgets/safeher_app_bar.dart';

class SosCallScreen extends ConsumerStatefulWidget {
  const SosCallScreen({super.key});

  @override
  ConsumerState<SosCallScreen> createState() => _SosCallScreenState();
}

class _SosCallScreenState extends ConsumerState<SosCallScreen>
    with TickerProviderStateMixin {
  Timer? _countdownTimer;
  int _secondsLeft = AppConstants.sosCountdown.inSeconds;
  bool _isTriggered = false;
  List<TrustedContact> _contacts = [];
  final LocalStorageService _storage = LocalStorageService();

  // Animation for circular countdown indicator
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: AppConstants.sosCountdown,
    )..forward();

    _loadContactsAndStart();
  }

  Future<void> _loadContactsAndStart() async {
    final list = await _storage.getContacts();
    if (mounted) {
      setState(() {
        _contacts = list;
      });
      _startCountdown();
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_secondsLeft <= 1) {
        timer.cancel();
        if (mounted) {
          setState(() {
            _secondsLeft = 0;
            _isTriggered = true;
          });
        }
        // Execute real native call
        await ref.read(sosServiceProvider).triggerCallSos(_contacts);
      } else {
        if (mounted) {
          setState(() => _secondsLeft--);
        }
      }
    });
  }

  void _cancelCall() {
    _countdownTimer?.cancel();
    _animCtrl.stop();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('SOS Call Cancelled safely.')),
      );
      context.pop();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  Widget _buildTopContactInfo() {
    if (_contacts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
        child: Row(
          children: [
            const Icon(Icons.group_off_rounded, color: Colors.white70, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No trusted contacts added yet. Calling emergency helpline 112 directly.',
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    final primaryContact = _contacts.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            child: Text(
              primaryContact.name.substring(0, 1).toUpperCase(),
              style: AppTextStyles.headlineMedium.copyWith(
                color: AppConstants.emergencyRedDark,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calling Primary Contact',
                  style: AppTextStyles.labelSmall.copyWith(color: Colors.white70),
                ),
                Text(
                  primaryContact.name,
                  style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                ),
                Text(
                  primaryContact.phone,
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          const Icon(Icons.phone_forwarded_rounded, color: Colors.white, size: 24),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0505),
      appBar: const SafeHerAppBar(
        title: 'Emergency SOS Call',
        showBackButton: false,
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppConstants.emergencyRedDark.withOpacity(0.3),
                const Color(0xFF1A0505),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                _buildTopContactInfo(),
                const Spacer(),

                // Big Countdown Ring
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: AnimatedBuilder(
                        animation: _animCtrl,
                        builder: (_, __) => CircularProgressIndicator(
                          value: 1.0 - _animCtrl.value,
                          strokeWidth: 16,
                          backgroundColor: Colors.white.withOpacity(0.08),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppConstants.emergencyRed,
                          ),
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                    ),
                    Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppConstants.emergencyRedDark.withOpacity(0.3),
                      ),
                      child: Center(
                        child: _isTriggered
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.call_made_rounded,
                                    color: Colors.white,
                                    size: 48,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'DIALING',
                                    style: AppTextStyles.labelLarge.copyWith(
                                      color: Colors.white,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$_secondsLeft',
                                    style: AppTextStyles.countdownTimer.copyWith(
                                      color: Colors.white,
                                      fontSize: 84,
                                    ),
                                  ),
                                  Text(
                                    'SECONDS',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: Colors.white70,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Subtitle helper
                Text(
                  _isTriggered
                      ? 'Direct Call initiated. Bypassing dialer UI.'
                      : 'If unanswered, auto-calling Contact 2 in 25s.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Disguise UI Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withOpacity(0.3)),
                    ),
                    onPressed: () {
                      // Navigate to fake call as cover UI while SOS runs
                      context.pushReplacement('/fake-call');
                    },
                    icon: const Icon(Icons.phonelink_ring_rounded),
                    label: const Text('Disguise with Fake Call UI'),
                  ),
                ),
                const SizedBox(height: 16),

                // Cancel SOS Slider / Button
                if (!_isTriggered)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.15),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _cancelCall,
                      child: Text(
                        'CANCEL SOS CALL',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.emergencyRed,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => context.pop(),
                      child: const Text('Back to Home'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
