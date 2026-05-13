import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/widgets/loading_overlay.dart';

class SplashOnboardingScreen extends StatefulWidget {
  const SplashOnboardingScreen({super.key});

  @override
  State<SplashOnboardingScreen> createState() => _SplashOnboardingScreenState();
}

class _SplashOnboardingScreenState extends State<SplashOnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageCtrl = PageController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _otpCtrl = TextEditingController();
  final AuthService _authService = AuthService();

  int _currentIndex = 0;
  bool _isLoading = false;
  String? _verificationId;
  bool _isSplash = true;

  // Animations for splash
  late final AnimationController _splashAnimCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _splashAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _splashAnimCtrl, curve: Curves.easeOutBack),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _splashAnimCtrl, curve: Curves.easeIn),
    );

    _splashAnimCtrl.forward();

    // End splash phase after delay
    Timer(AppConstants.splashDuration, () {
      if (mounted) {
        setState(() => _isSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _splashAnimCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid phone number')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final formattedPhone = phone.startsWith('+') ? phone : '+91$phone';
      _verificationId = await _authService.sendOtp(formattedPhone);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP sent! Use 123456 in mock mode.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send OTP: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpCtrl.text.trim();
    if (otp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the OTP')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.verifyOtp(
        verificationId: _verificationId ?? 'mock_verification_id',
        smsCode: otp,
      );
      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildSplash() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.splashBg),
        child: Center(
          child: AnimatedBuilder(
            animation: _splashAnimCtrl,
            builder: (context, child) => FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Shield Logo representation
                    Container(
                      width: 120,
                      height: 120,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x66000000),
                            blurRadius: 30,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.security_rounded,
                          size: 64,
                          color: AppConstants.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppConstants.appName,
                      style: AppTextStyles.displayLarge.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppConstants.tagline,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: Colors.white.withOpacity(0.9),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlideIcon(String iconType) {
    IconData iconData;
    Color bgColor;
    switch (iconType) {
      case 'sos':
        iconData = Icons.touch_app_rounded;
        bgColor = AppConstants.emergencyRed;
        break;
      case 'map':
        iconData = Icons.map_rounded;
        bgColor = AppConstants.warningOrange;
        break;
      default:
        iconData = Icons.shield_rounded;
        bgColor = AppConstants.safeGreen;
        break;
    }

    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor.withOpacity(0.12),
      ),
      child: Center(
        child: Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bgColor,
            boxShadow: [
              BoxShadow(
                color: bgColor.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(iconData, size: 54, color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isSplash) return _buildSplash();

    final slides = AppConstants.onboardingSlides;

    return Scaffold(
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Authenticating...',
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                // Top header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: AppConstants.primary,
                      ),
                    ),
                    if (_verificationId == null)
                      TextButton(
                        onPressed: () => _pageCtrl.animateToPage(
                          slides.length - 1,
                          duration: AppConstants.animMedium,
                          curve: Curves.easeOut,
                        ),
                        child: Text(
                          'Skip',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                  ],
                ),

                // Main slider area
                Expanded(
                  child: PageView.builder(
                    controller: _pageCtrl,
                    itemCount: slides.length,
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemBuilder: (_, i) {
                      final slide = slides[i];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildSlideIcon(slide['icon'] ?? 'shield'),
                          const SizedBox(height: 48),
                          Text(
                            slide['title'] ?? '',
                            style: AppTextStyles.displayMedium.copyWith(
                              color: const Color(0xFF1A1A2E),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              slide['subtitle'] ?? '',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: Colors.grey.shade600,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Dot Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    slides.length,
                    (i) => AnimatedContainer(
                      duration: AppConstants.animFast,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _currentIndex ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _currentIndex
                            ? AppConstants.primary
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Auth or Slide Controls
                AnimatedSwitcher(
                  duration: AppConstants.animMedium,
                  child: _currentIndex == slides.length - 1 || _verificationId != null
                      ? _buildAuthSection()
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              _pageCtrl.nextPage(
                                duration: AppConstants.animMedium,
                                curve: Curves.easeOut,
                              );
                            },
                            child: const Text('Next'),
                          ),
                        ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthSection() {
    return Column(
      key: const ValueKey('auth_section'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_verificationId == null) ...[
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: 'Enter 10-digit number',
              prefixIcon: Icon(Icons.phone_rounded),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sendOtp,
              child: const Text('Send OTP'),
            ),
          ),
        ] else ...[
          TextField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Enter OTP',
              hintText: 'e.g. 123456',
              prefixIcon: Icon(Icons.lock_outline_rounded),
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _verifyOtp,
              child: const Text('Verify & Secure Me'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() => _verificationId = null),
            child: const Text('Change Phone Number'),
          ),
        ],
      ],
    );
  }
}
