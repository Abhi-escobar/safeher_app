import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/network/connectivity_service.dart';
import '../../app/theme/app_text_styles.dart';

class ConnectivityBanner extends StatefulWidget {
  const ConnectivityBanner({super.key});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner>
    with SingleTickerProviderStateMixin {
  final ConnectivityService _service = ConnectivityService();
  StreamSubscription<bool>? _sub;
  bool _online = true;
  late final AnimationController _slideCtrl;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));

    _service.isOnline().then((v) {
      if (mounted) {
        setState(() => _online = v);
        if (!v) _slideCtrl.forward();
      }
    });
    _sub = _service.watchOnlineStatus().listen((v) {
      if (!mounted) return;
      setState(() => _online = v);
      if (!v) {
        _slideCtrl.forward();
      } else {
        _slideCtrl.reverse();
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_online) return const SizedBox.shrink();
    return SlideTransition(
      position: _slideAnim,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF9500), Color(0xFFFF6B00)],
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Offline — SMS & direct call still work!',
                style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
