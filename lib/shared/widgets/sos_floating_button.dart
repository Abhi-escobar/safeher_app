import 'package:flutter/material.dart';
import '../../../app/constants/app_constants.dart';

/// Reusable pulsing red SOS Floating Action Button used on map screens.
class SosFloatingButton extends StatefulWidget {
  final VoidCallback onTap;
  const SosFloatingButton({super.key, required this.onTap});

  @override
  State<SosFloatingButton> createState() => _SosFloatingButtonState();
}

class _SosFloatingButtonState extends State<SosFloatingButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: false);
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _opacityAnim = Tween<double>(begin: 0.6, end: 0.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse ring
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Container(
              width: 60 * _scaleAnim.value,
              height: 60 * _scaleAnim.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppConstants.emergencyRed
                    .withOpacity(_opacityAnim.value),
              ),
            ),
          ),
          // Button
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppConstants.emergencyRed,
              boxShadow: [
                BoxShadow(
                  color: Color(0x80FF3B30),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_rounded, color: Colors.white, size: 20),
                Text(
                  'SOS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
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
