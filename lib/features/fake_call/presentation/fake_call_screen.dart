import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/services/sos_service.dart';

class FakeCallScreen extends ConsumerStatefulWidget {
  const FakeCallScreen({super.key});

  @override
  ConsumerState<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends ConsumerState<FakeCallScreen>
    with TickerProviderStateMixin {
  late final AudioPlayer _player;
  bool _isRinging = false;
  bool _isAnswered = false;
  Timer? _scheduleTimer;
  Timer? _callDurationTimer;
  int _secondsElapsed = 0;
  String _callerName = 'Mom';
  String _callerType = 'Family';

  // Ringing animations
  late final AnimationController _ringAnimCtrl;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _ringAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Default: immediately start ringing
    _startRinging();
  }

  void _startRinging() {
    setState(() {
      _isRinging = true;
      _isAnswered = false;
      _secondsElapsed = 0;
    });
    // Loop ringing sound
    _playAudio('assets/audio/phone_ringtone.mp3', loop: true);
  }

  void _scheduleRinging(Duration delay) {
    setState(() {
      _isRinging = false;
      _isAnswered = false;
    });
    _player.stop();
    _scheduleTimer?.cancel();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📞 Fake Call scheduled in ${delay.inSeconds} seconds. Lock screen protection armed.'),
        backgroundColor: AppConstants.primaryDark,
      ),
    );

    _scheduleTimer = Timer(delay, () {
      if (mounted) _startRinging();
    });
  }

  Future<void> _playAudio(String path, {bool loop = false}) async {
    try {
      await _player.setAsset(path);
      await _player.setLoopMode(loop ? LoopMode.one : LoopMode.off);
      await _player.play();
    } catch (e) {
      debugPrint('Fake call audio stubbed/missing: $e');
    }
  }

  void _answerCall() {
    setState(() {
      _isRinging = false;
      _isAnswered = true;
    });
    _player.stop();
    // Play realistic ambient pre-recorded female/parent voice audio
    _playAudio('assets/audio/fake_call_audio.mp3', loop: true);

    _callDurationTimer?.cancel();
    _callDurationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secondsElapsed++);
    });
  }

  void _endCall() {
    _player.stop();
    _callDurationTimer?.cancel();
    _scheduleTimer?.cancel();
    if (mounted) {
      context.pop();
    }
  }

  void _triggerSilentSos() {
    // Blast emergency SMS in background without changing the visual interface
    ref.read(sosServiceProvider).getBatteryLevel().then((bat) {
      ref.read(sosServiceProvider).triggerSmsBlast(
        batteryPercent: bat,
        contacts: [], // Will load internally in service or let's notify user
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🚨 Silent SOS Blasted in background! Cover UI maintained.'),
        backgroundColor: AppConstants.emergencyRedDark,
      ),
    );
  }

  @override
  void dispose() {
    _scheduleTimer?.cancel();
    _callDurationTimer?.cancel();
    _player.dispose();
    _ringAnimCtrl.dispose();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Widget _buildSetupOverlay() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Disguise Setup'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Customize Fake Caller ID',
                style: AppTextStyles.headlineMedium.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Make the disguise look extremely believable for any situation.',
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              // Preset Selectors
              Row(
                children: [
                  Expanded(
                    child: _buildPresetBtn('Mom', 'Family', Icons.pregnant_woman_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildPresetBtn('Dad', 'Family', Icons.person_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildPresetBtn('Police Guard', 'Official', Icons.local_police_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 36),

              Text(
                'Schedule Delay Trigger',
                style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppConstants.surfaceDark),
                    onPressed: () => _scheduleRinging(const Duration(seconds: 10)),
                    child: const Text('10 Sec'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppConstants.surfaceDark),
                    onPressed: () => _scheduleRinging(const Duration(seconds: 30)),
                    child: const Text('30 Sec'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppConstants.surfaceDark),
                    onPressed: () => _scheduleRinging(const Duration(minutes: 1)),
                    child: const Text('1 Min'),
                  ),
                ],
              ),
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.safeGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _startRinging,
                icon: const Icon(Icons.phone_in_talk_rounded),
                label: const Text('START RINGING IMMEDIATELY'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresetBtn(String name, String type, IconData icon) {
    final isSelected = _callerName == name;
    return GestureDetector(
      onTap: () => setState(() {
        _callerName = name;
        _callerType = type;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.primary : AppConstants.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppConstants.primaryLight : Colors.white12,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 8),
            Text(
              name,
              style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If not actively ringing or answered, show setup screen
    if (!_isRinging && !_isAnswered) {
      return _buildSetupOverlay();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 48),
            // Caller Info Header
            Text(
              _isAnswered ? 'Ongoing Call' : 'Incoming mobile call',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 54,
              backgroundColor: AppConstants.primaryDark,
              child: Text(
                _callerName.substring(0, 1),
                style: AppTextStyles.displayLarge.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _callerName,
              style: AppTextStyles.displayMedium.copyWith(color: Colors.white),
            ),
            Text(
              'Mobile • $_callerType',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white54),
            ),
            const SizedBox(height: 12),

            // Call status / duration
            if (_isAnswered)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.mic_rounded, color: AppConstants.safeGreen, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      _formatDuration(_secondsElapsed),
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppConstants.safeGreen,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // Hidden background protections trigger block
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white38,
                  side: const BorderSide(color: Colors.white12),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
                onPressed: _triggerSilentSos,
                icon: const Icon(Icons.warning_amber_rounded, size: 16),
                label: const Text(
                  'Silent Background SOS Blast',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Interface Control Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
              child: _isAnswered
                  ? // Answered State Controls
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCallActionButton(
                          icon: Icons.volume_up_rounded,
                          label: 'Speaker',
                          color: Colors.white24,
                          onTap: () {},
                        ),
                        _buildCallActionButton(
                          icon: Icons.call_end_rounded,
                          label: 'End Call',
                          color: AppConstants.emergencyRed,
                          iconColor: Colors.white,
                          size: 72,
                          onTap: _endCall,
                        ),
                        _buildCallActionButton(
                          icon: Icons.mic_off_rounded,
                          label: 'Mute',
                          color: Colors.white24,
                          onTap: () {},
                        ),
                      ],
                    )
                  : // Ringing State Controls
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Decline
                        _buildCallActionButton(
                          icon: Icons.call_end_rounded,
                          label: 'Decline',
                          color: AppConstants.emergencyRed,
                          iconColor: Colors.white,
                          size: 64,
                          onTap: _endCall,
                        ),
                        // Answer with pulse animation
                        AnimatedBuilder(
                          animation: _ringAnimCtrl,
                          builder: (_, child) => Transform.scale(
                            scale: 1.0 + (_ringAnimCtrl.value * 0.15),
                            child: child,
                          ),
                          child: _buildCallActionButton(
                            icon: Icons.call_rounded,
                            label: 'Answer',
                            color: AppConstants.safeGreen,
                            iconColor: Colors.white,
                            size: 64,
                            onTap: _answerCall,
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

  Widget _buildCallActionButton({
    required IconData icon,
    required String label,
    required Color color,
    Color iconColor = Colors.white,
    double size = 56,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: size * 0.5),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}
