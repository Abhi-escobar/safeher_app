import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/constants/app_constants.dart';
import '../../../shared/models/trusted_contact.dart';
import '../../../shared/services/sos_service.dart';

class TrustedContactsScreen extends ConsumerStatefulWidget {
  const TrustedContactsScreen({super.key});

  @override
  ConsumerState<TrustedContactsScreen> createState() => _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends ConsumerState<TrustedContactsScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(trustedContactsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Trusted Contacts')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone number')),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: contacts.length >= AppConstants.maxTrustedContacts
                  ? null
                  : () {
                      final next = [...contacts]
                        ..add(
                          TrustedContact(
                            id: const Uuid().v4(),
                            name: _name.text.trim(),
                            phone: _phone.text.trim(),
                            priority: contacts.length + 1,
                          ),
                        );
                      ref.read(trustedContactsProvider.notifier).state = next;
                      _name.clear();
                      _phone.clear();
                    },
              child: Text('Add Contact (${contacts.length}/${AppConstants.maxTrustedContacts})'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: contacts.length,
                onReorder: (oldIndex, newIndex) {
                  final list = [...contacts];
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = list.removeAt(oldIndex);
                  list.insert(newIndex, item);
                  final normalized = [
                    for (var i = 0; i < list.length; i++)
                      TrustedContact(
                        id: list[i].id,
                        name: list[i].name,
                        phone: list[i].phone,
                        photoUrl: list[i].photoUrl,
                        priority: i + 1,
                      ),
                  ];
                  ref.read(trustedContactsProvider.notifier).state = normalized;
                },
                itemBuilder: (_, i) {
                  final c = contacts[i];
                  return ListTile(
                    key: ValueKey(c.id),
                    leading: CircleAvatar(child: Text('${c.priority}')),
                    title: Text(c.name),
                    subtitle: Text(c.phone),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        final next = [...contacts]..removeAt(i);
                        ref.read(trustedContactsProvider.notifier).state = next;
                      },
                    ),
                  );
                },
              ),
            ),
            OutlinedButton(
              onPressed: contacts.isEmpty
                  ? null
                  : () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Test SOS: simulated successful delivery to all contacts.')),
                      ),
              child: const Text('Test SOS'),
            ),
          ],
        ),
      ),
    );
  }
}
