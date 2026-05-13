import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../../shared/models/trusted_contact.dart';
import '../../../shared/widgets/safeher_app_bar.dart';

class TrustedContactsScreen extends ConsumerStatefulWidget {
  const TrustedContactsScreen({super.key});

  @override
  ConsumerState<TrustedContactsScreen> createState() =>
      _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends ConsumerState<TrustedContactsScreen> {
  List<TrustedContact> _contacts = [];
  bool _isLoading = true;
  final LocalStorageService _storage = LocalStorageService();

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final list = await _storage.getContacts();
    if (mounted) {
      setState(() {
        _contacts = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveContacts() async {
    await _storage.saveContacts(_contacts);
    if (mounted) setState(() {});
  }

  void _showAddDialog() {
    if (_contacts.length >= AppConstants.maxTrustedContacts) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 5 trusted contacts allowed. Remove one first.'),
        ),
      );
      return;
    }

    _nameCtrl.clear();
    _phoneCtrl.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add Trusted Contact',
              style: AppTextStyles.headlineMedium.copyWith(color: const Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 8),
            Text(
              'This person will immediately receive your SMS SOS blasts and automatic direct phone calls during emergencies.',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Contact Full Name',
                hintText: 'e.g. Mom, Jane Doe',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Phone Number',
                hintText: 'Enter 10 digit number',
                prefixIcon: Icon(Icons.phone_rounded),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final name = _nameCtrl.text.trim();
                final phone = _phoneCtrl.text.trim();

                if (name.isEmpty || phone.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter both name and phone number')),
                  );
                  return;
                }

                Navigator.of(ctx).pop();
                setState(() {
                  _contacts.add(
                    TrustedContact(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      phone: phone,
                      priority: _contacts.length + 1,
                    ),
                  );
                });
                _saveContacts();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✅ $name added to Trusted Contacts!'),
                    backgroundColor: AppConstants.safeGreen,
                  ),
                );
              },
              child: const Text('SAVE TRUSTED CONTACT'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _deleteContact(int index) {
    final removed = _contacts[index];
    setState(() {
      _contacts.removeAt(index);
      // Re-assign priority indices cleanly
      for (var i = 0; i < _contacts.length; i++) {
        _contacts[i] = _contacts[i].copyWith(priority: i + 1);
      }
    });
    _saveContacts();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed ${removed.name}'),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppConstants.primaryLight,
          onPressed: () {
            setState(() {
              _contacts.insert(index, removed);
              for (var i = 0; i < _contacts.length; i++) {
                _contacts[i] = _contacts[i].copyWith(priority: i + 1);
              }
            });
            _saveContacts();
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SafeHerAppBar(title: 'Trusted Contacts'),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Upper limit banner status
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: _contacts.isEmpty
                          ? AppConstants.emergencyRed.withOpacity(0.08)
                          : AppConstants.safeGreen.withOpacity(0.08),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _contacts.isEmpty ? Icons.warning_rounded : Icons.shield_rounded,
                          color: _contacts.isEmpty ? AppConstants.emergencyRed : AppConstants.safeGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _contacts.isEmpty
                                ? 'Critical: You have no trusted contacts added! SOS features will rely on helpline numbers.'
                                : '${_contacts.length}/5 configured. Swipe left on any card to delete.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: _contacts.isEmpty
                                  ? AppConstants.emergencyRedDark
                                  : const Color(0xFF1A1A2E),
                              fontWeight: _contacts.isEmpty ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Contacts dynamic listing view
                  Expanded(
                    child: _contacts.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppConstants.primaryLight.withOpacity(0.1),
                                    ),
                                    child: const Icon(
                                      Icons.group_add_rounded,
                                      size: 64,
                                      color: AppConstants.primaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No Guardian Angels Yet',
                                    style: AppTextStyles.headlineMedium.copyWith(
                                      color: const Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tap the plus button below to easily assign parents, relatives, or close companions to guard you.',
                                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey.shade500),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(20),
                            itemCount: _contacts.length,
                            itemBuilder: (context, index) {
                              final contact = _contacts[index];
                              return Dismissible(
                                key: Key(contact.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: AppConstants.emergencyRed,
                                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                                ),
                                onDismissed: (_) => _deleteContact(index),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                                    border: Border.all(color: Colors.grey.shade100),
                                    boxShadow: const [
                                      BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 2)),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    leading: CircleAvatar(
                                      radius: 24,
                                      backgroundColor: index == 0
                                          ? AppConstants.emergencyRed.withOpacity(0.12)
                                          : AppConstants.primaryLight.withOpacity(0.12),
                                      child: Text(
                                        '#${contact.priority}',
                                        style: AppTextStyles.labelLarge.copyWith(
                                          color: index == 0
                                              ? AppConstants.emergencyRedDark
                                              : AppConstants.primaryDark,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      contact.name,
                                      style: AppTextStyles.labelLarge.copyWith(color: const Color(0xFF1A1A2E)),
                                    ),
                                    subtitle: Text(
                                      contact.phone,
                                      style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey.shade600),
                                    ),
                                    trailing: const Icon(Icons.chevron_left_rounded, color: Colors.grey),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  // Bottom Trigger Action Button
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        onPressed: _showAddDialog,
                        icon: const Icon(Icons.person_add_rounded),
                        label: const Text('ADD GUARDIAN CONTACT'),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
