import 'package:flutter/material.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  bool _autoResendSms = true;
  bool _nightModeRouting = true;
  bool _zoneAlerts = true;

  final TextEditingController _name = TextEditingController(text: 'SafeHer User');
  final TextEditingController _phone = TextEditingController(text: '+91-0000000000');
  final TextEditingController _pin = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
          const SizedBox(height: 12),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
          TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone number')),
          const SizedBox(height: 12),
          TextField(
            controller: _pin,
            keyboardType: TextInputType.number,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Change SOS PIN'),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Auto-resend SMS'),
            value: _autoResendSms,
            onChanged: (v) => setState(() => _autoResendSms = v),
          ),
          SwitchListTile(
            title: const Text('Night mode routing'),
            value: _nightModeRouting,
            onChanged: (v) => setState(() => _nightModeRouting = v),
          ),
          SwitchListTile(
            title: const Text('Zone entry alerts'),
            value: _zoneAlerts,
            onChanged: (v) => setState(() => _zoneAlerts = v),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.badge),
            title: const Text('Emergency ID Card'),
            subtitle: const Text('Tap to share emergency profile card'),
            trailing: const Icon(Icons.share),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Emergency ID card generated for sharing.')),
            ),
          ),
        ],
      ),
    );
  }
}
