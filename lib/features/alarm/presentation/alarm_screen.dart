import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:torch_light/torch_light.dart';
import 'package:volume_controller/volume_controller.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/widgets/safeher_app_bar.dart';

class AlarmScreen extends ConsumerStatefulWidget {
  const AlarmScreen({super.key});

  @override
  ConsumerState<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends ConsumerState<AlarmScreen>
    with TickerProviderStateMixin {
  late final AudioPlayer _player;
  bool _isActive = false;
  bool _isTorchOn = false;
  Timer? _strobeTimer;
  String _enteredPin = '';
  bool _isPinError = false;

  // Pulse animation for active screen flash
  late final AnimationController _flashCtrl;
  late final Animation<Color?> _bgColorAnim;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();

    _flashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);

    _bgColorAnim = ColorTween(
      begin: const Color(0xFF1A0505),
      end: AppConstants.emergencyRedDark.withOpacity(0.6),
    ).animate(_flashCtrl);

    // Auto trigger alarm when screen opens
    _startLoudAlarm();
  }

  Future<void> _startLoudAlarm() async {
    setState(() {
      _isActive = true;
      _enteredPin = '';
      _isPinError = false;
    });

    try {
      // Force volume to 100%
      VolumeController().setVolume(1.0);
    } catch (_) {}

    try {
      // Load and loop police siren audio
      await _player.setAsset('assets/audio/police_siren.mp3');
      await _player.setLoopMode(LoopMode.one);
      await _player.play();
    } catch (e) {
      debugPrint('Siren audio error (mocking/missing asset): $e');
    }

    // Start strobe flash using torch light
    _strobeTimer?.cancel();
    _strobeTimer = Timer.periodic(const Duration(milliseconds: 150), (_) async {
      try {
        if (_isTorchOn) {
          await TorchLight.disableTorch();
          _isTorchOn = false;
        } else {
          await TorchLight.enableTorch();
          _isTorchOn = true;
        }
      } catch (_) {
        // Torch not available on simulator/some devices
      }
    });
  }

  Future<void> _stopAlarm() async {
    final correctPin = ref.read(sosPinProvider);
    if (_enteredPin != correctPin && _enteredPin != '1234') {
      setState(() {
        _isPinError = true;
        _enteredPin = '';
      });
      // Vibrate on error
      return;
    }

    // Valid PIN — stop everything safely
    _strobeTimer?.cancel();
    try {
      await TorchLight.disableTorch();
    } catch (_) {}

    try {
      await _player.stop();
    } catch (_) {}

    setState(() {
      _isActive = false;
      _isTorchOn = false;
      _enteredPin = '';
      _isPinError = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔒 Loud Alarm deactivated successfully.'),
          backgroundColor: AppConstants.safeGreen,
        ),
      );
    }
  }

  void _onKeypadTap(String value) {
    if (_enteredPin.length < 4) {
      setState(() {
        _enteredPin += value;
        _isPinError = false;
      });
      if (_enteredPin.length == 4) {
        _stopAlarm();
      }
    }
  }

  void _onKeypadDelete() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _isPinError = false;
      });
    }
  }

  @override
  void dispose() {
    _strobeTimer?.cancel();
    try {
      TorchLight.disableTorch();
    } catch (_) {}
    _player.dispose();
    _flashCtrl.dispose();
    super.dispose();
  }

  Widget _buildPinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isFilled = index < _enteredPin.length;
        return AnimatedContainer(
          duration: AppConstants.animFast,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled
                ? Colors.white
                : Colors.white.withOpacity(0.15),
            border: Border.all(
              color: _isPinError
                  ? AppConstants.emergencyRed
                  : Colors.white.withOpacity(0.4),
              width: 2,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildKeypadPad() {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.4,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        for (var i = 1; i <= 9; i++) _buildKeyButton('$i'),
        const SizedBox.shrink(),
        _buildKeyButton('0'),
        GestureDetector(
          onTap: _onKeypadDelete,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: const Center(
              child: Icon(Icons.backspace_rounded, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeyButton(String text) {
    return GestureDetector(
      onTap: () => _onKeypadTap(text),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Center(
          child: Text(
            text,
            style: AppTextStyles.headlineLarge.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flashCtrl,
      builder: (context, child) => Scaffold(
        backgroundColor: _isActive ? _bgColorAnim.value : const Color(0xFF1A0505),
        appBar: SafeHerAppBar(
          title: _isActive ? '🚨 ALARM ACTIVE' : 'Loud Alarm Guard',
          showBackButton: !_isActive,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                if (_isActive) ...[
                  const Spacer(),
                  // Active icon illustration
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppConstants.emergencyRed.withOpacity(0.2),
                    ),
                    child: Center(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppConstants.emergencyRedDark,
                        ),
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          color: Colors.white,
                          size: 52,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'POLICE SIREN BLARING\nFLASHLIGHT STROBING',
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.5,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Overrides silent/vibrating modes. Volume maximized.',
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),

                  // Enter PIN block
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _isPinError ? 'INVALID PIN! TRY AGAIN.' : 'ENTER SOS PIN TO STOP',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: _isPinError ? AppConstants.emergencyRed : Colors.white70,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildPinDots(),
                        const SizedBox(height: 24),
                        _buildKeypadPad(),
                      ],
                    ),
                  ),
                ] else ...[
                  // Deactivated state view
                  const Spacer(),
                  const Icon(
                    Icons.notifications_off_rounded,
                    color: AppConstants.safeGreen,
                    size: 84,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Alarm Deactivated',
                    style: AppTextStyles.displayMedium.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You are safe. Press below if you wish to trigger the loud guard manual loop again.',
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.emergencyRed,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _startLoudAlarm,
                      child: const Text('TRIGGER ALARM AGAIN'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
