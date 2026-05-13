import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/providers/user_provider.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/widgets/safeher_app_bar.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();

  void _showEditNameDialog(String currentName) {
    _nameCtrl.text = currentName;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update User Name'),
        content: TextField(
          controller: _nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Enter your full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = _nameCtrl.text.trim();
              if (newName.isNotEmpty) {
                ref.read(userNameProvider.notifier).update(newName);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Name updated to $newName'),
                    backgroundColor: AppConstants.safeGreen,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangePinDialog() {
    _pinCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change SOS Security PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Used to securely disable blaring alarms and active emergency triggers.',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Enter new 4-digit PIN',
                counterText: '',
                prefixIcon: Icon(Icons.password_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.emergencyRed),
            onPressed: () {
              final newPin = _pinCtrl.text.trim();
              if (newPin.length == 4) {
                ref.read(sosPinProvider.notifier).update(newPin);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🔒 SOS Deactivation PIN changed successfully!'),
                    backgroundColor: AppConstants.safeGreen,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN must be exactly 4 digits')),
                );
              }
            },
            child: const Text('Update PIN'),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) {
      context.go('/splash');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(userNameProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: const SafeHerAppBar(title: 'Profile & Settings'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Profile Header Block
              Container(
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
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: AppConstants.primaryLight, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          userName.substring(0, 1).toUpperCase(),
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: AppConstants.primaryDark,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: AppTextStyles.headlineSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Active Guardian Base',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_rounded, color: Colors.white),
                      onPressed: () => _showEditNameDialog(userName),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Emergency Configuration Category
              Text(
                'Emergency Setup',
                style: AppTextStyles.labelMedium.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),

              _buildSettingsCard(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryLight.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.group_rounded, color: AppConstants.primary),
                    ),
                    title: Text('Trusted Contacts', style: AppTextStyles.labelLarge),
                    subtitle: Text('Manage SMS/Call list', style: AppTextStyles.bodySmall),
                    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                    onTap: () => context.push('/contacts'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppConstants.emergencyRed.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.password_rounded, color: AppConstants.emergencyRed),
                    ),
                    title: Text('Change SOS PIN', style: AppTextStyles.labelLarge),
                    subtitle: Text('Default code: 1234', style: AppTextStyles.bodySmall),
                    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                    onTap: _showChangePinDialog,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Smart Safeguards Category
              Text(
                'Smart Safeguards',
                style: AppTextStyles.labelMedium.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),

              _buildSettingsCard(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.sms_failed_rounded, color: AppConstants.primary),
                    title: Text('Auto-Resend SOS SMS', style: AppTextStyles.labelLarge),
                    subtitle: Text('Blast location periodically', style: AppTextStyles.bodySmall),
                    value: settings.autoResendSms,
                    activeColor: AppConstants.primary,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setAutoResend(val);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.mode_night_rounded, color: AppConstants.warningOrange),
                    title: Text('Night Routing Mode', style: AppTextStyles.labelLarge),
                    subtitle: Text('Prioritize well-lit busy routes', style: AppTextStyles.bodySmall),
                    value: settings.nightModeRouting,
                    activeColor: AppConstants.warningOrange,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setNightMode(val);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.crisis_alert_rounded, color: AppConstants.emergencyRed),
                    title: Text('Crime Zone Alerts', style: AppTextStyles.labelLarge),
                    subtitle: Text('Warn instantly if entering bad zone', style: AppTextStyles.bodySmall),
                    value: settings.zoneAlerts,
                    activeColor: AppConstants.emergencyRed,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setZoneAlerts(val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Appearance & App System
              Text(
                'System Integration',
                style: AppTextStyles.labelMedium.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),

              _buildSettingsCard(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_rounded, color: Colors.blueGrey),
                    title: Text('Dark Mode Appearance', style: AppTextStyles.labelLarge),
                    subtitle: Text('High contrast low-light view', style: AppTextStyles.bodySmall),
                    value: settings.darkMode,
                    activeColor: Colors.blueGrey,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setDarkMode(val);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.help_outline_rounded, color: Colors.grey),
                    title: Text('Hardware Triggers Manual', style: AppTextStyles.labelLarge),
                    subtitle: Text('Power 2x/3x, Volume keys mapping', style: AppTextStyles.bodySmall),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Hardware Gestures'),
                          content: const Text(
                            '• Power Double Tap: SOS Call\n'
                            '• Power Triple Tap: SOS SMS Blast\n'
                            '• Volume Down 3x: Fake Call UI\n'
                            '• Volume Up 3x: Loud Guard Alarm',
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 36),

              // Sign Out Block
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppConstants.emergencyRed,
                    side: const BorderSide(color: AppConstants.emergencyRed, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('SECURE SIGN OUT'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: const [
          BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }
}
