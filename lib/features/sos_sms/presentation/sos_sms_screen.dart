import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../../shared/models/trusted_contact.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/services/location_service.dart';
import '../../../shared/services/sos_service.dart';
import '../../../shared/widgets/safeher_app_bar.dart';

class SosSmsScreen extends ConsumerStatefulWidget {
  const SosSmsScreen({super.key});

  @override
  ConsumerState<SosSmsScreen> createState() => _SosSmsScreenState();
}

class _SosSmsScreenState extends ConsumerState<SosSmsScreen> {
  bool _isSending = false;
  Position? _currentPos;
  bool _isLoadingLocation = true;
  List<TrustedContact> _contacts = [];
  final LocalStorageService _storage = LocalStorageService();
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final list = await _storage.getContacts();
    final pos = await _locationService.getCurrentPosition();
    if (mounted) {
      setState(() {
        _contacts = list;
        _currentPos = pos;
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _blastSms({required bool autoResend}) async {
    if (_contacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No trusted contacts configured. Add contacts first.')),
      );
      return;
    }

    setState(() => _isSending = true);
    final sosService = ref.read(sosServiceProvider);
    final battery = await sosService.getBatteryLevel();

    // Trigger immediate blast
    await sosService.triggerSmsBlast(
      batteryPercent: battery,
      contacts: _contacts,
    );

    if (autoResend) {
      sosService.startAutoResend(
        sendNow: () async {
          final updatedBattery = await sosService.getBatteryLevel();
          await sosService.triggerSmsBlast(
            batteryPercent: updatedBattery,
            contacts: _contacts,
          );
        },
      );
    }

    if (mounted) {
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🚨 SOS SMS blasted to ${_contacts.length} trusted contacts!'),
          backgroundColor: AppConstants.emergencyRedDark,
        ),
      );
    }
  }

  Future<void> _markSafe() async {
    final sosService = ref.read(sosServiceProvider);
    sosService.stopAutoResend();

    if (_contacts.isNotEmpty) {
      setState(() => _isSending = true);
      await sosService.sendSafeConfirmation(_contacts);
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ "I am Safe" confirmation sent to all contacts.'),
            backgroundColor: AppConstants.safeGreen,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auto-resend stopped successfully.')),
      );
    }
  }

  Widget _buildSmsPreview(String userName) {
    final mapLink = _currentPos == null
        ? (_isLoadingLocation ? 'Fetching GPS...' : 'Location unavailable (Offline/No Signal)')
        : _locationService.buildMapLink(_currentPos!);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: const Color(0xFFFFE5E5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppConstants.emergencyRed.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppConstants.emergencyRed.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'SMS PREVIEW',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppConstants.emergencyRedDark,
                  ),
                ),
              ),
              const Spacer(),
              if (_isLoadingLocation)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  _currentPos != null ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
                  color: _currentPos != null ? AppConstants.safeGreen : Colors.grey,
                  size: 16,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '🚨 EMERGENCY! $userName needs help!\n'
            '📍 Location: $mapLink\n'
            '🕐 Time: [Live Timestamp]\n'
            '🔋 Battery: [Live Battery %]\n'
            '-- Sent via SafeHer App',
            style: AppTextStyles.bodyMedium.copyWith(
              color: const Color(0xFF1A1A2E),
              height: 1.5,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipientsList() {
    if (_contacts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          '⚠️ No contacts added. Please add Trusted Contacts in settings.',
          style: AppTextStyles.labelMedium.copyWith(color: AppConstants.emergencyRed),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recipients (${_contacts.length}/5)',
          style: AppTextStyles.labelMedium.copyWith(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _contacts.map((c) {
            return Chip(
              avatar: CircleAvatar(
                backgroundColor: AppConstants.primaryLight,
                child: Text(
                  c.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
              label: Text(c.name),
              backgroundColor: Colors.white,
              side: BorderSide(color: Colors.grey.shade200),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(userNameProvider);
    final settings = ref.watch(settingsProvider);
    final sosService = ref.watch(sosServiceProvider);
    final isResendingActive = sosService.isResending;

    return Scaffold(
      appBar: const SafeHerAppBar(title: 'Offline SMS Blast'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info block
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppGradients.cardPurple,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.signal_cellular_alt_rounded, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Uses carrier network directly. Bypasses internet requirement entirely.',
                        style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Preview box
              _buildSmsPreview(userName),
              const SizedBox(height: 20),

              // Recipients
              _buildRecipientsList(),
              const SizedBox(height: 24),

              // Resend Toggle Switch
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Auto-resend every 10 mins',
                    style: AppTextStyles.labelLarge.copyWith(color: const Color(0xFF1A1A2E)),
                  ),
                  subtitle: Text(
                    isResendingActive
                        ? 'Active — Resending periodically'
                        : 'Continuously blast SMS until marked safe',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isResendingActive ? AppConstants.safeGreen : Colors.grey.shade500,
                      fontWeight: isResendingActive ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  value: settings.autoResendSms,
                  activeColor: AppConstants.primary,
                  onChanged: (val) {
                    ref.read(settingsProvider.notifier).setAutoResend(val);
                  },
                ),
              ),
              const SizedBox(height: 32),

              // Main Trigger Buttons
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.emergencyRed,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 4,
                  shadowColor: AppConstants.emergencyRed.withOpacity(0.4),
                ),
                onPressed: _isSending ? null : () => _blastSms(autoResend: settings.autoResendSms),
                child: _isSending
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        'BLAST SOS SMS NOW',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              // Mark Safe confirmation button
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppConstants.safeGreen,
                  side: const BorderSide(color: AppConstants.safeGreen, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isSending ? null : _markSafe,
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(
                  'I AM SAFE (STOP RESENDING)',
                  style: AppTextStyles.labelLarge.copyWith(letterSpacing: 1.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
