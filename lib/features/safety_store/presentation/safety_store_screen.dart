import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SafetyStoreScreen extends StatefulWidget {
  const SafetyStoreScreen({super.key});

  @override
  State<SafetyStoreScreen> createState() => _SafetyStoreScreenState();
}

class _SafetyStoreScreenState extends State<SafetyStoreScreen> {
  final TextEditingController _search = TextEditingController();
  String _category = 'All';

  final List<Map<String, dynamic>> _products = [
    {'name': 'Pepper Spray', 'category': 'Pepper Spray', 'rating': 4.6, 'price': 499, 'url': 'https://www.amazon.in/'},
    {'name': 'Safety Torch', 'category': 'Torch', 'rating': 4.2, 'price': 699, 'url': 'https://www.flipkart.com/'},
    {'name': 'Safety Bracelet', 'category': 'Safety Bracelet', 'rating': 4.1, 'price': 899, 'url': 'https://www.amazon.in/'},
    {'name': 'GPS Tracker', 'category': 'GPS Tracker', 'rating': 4.8, 'price': 1999, 'url': 'https://www.flipkart.com/'},
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _products.where((p) {
      final byCategory = _category == 'All' || p['category'] == _category;
      final bySearch = p['name'].toString().toLowerCase().contains(_search.text.toLowerCase());
      return byCategory && bySearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Store')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search safety products'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Category: '),
                DropdownButton<String>(
                  value: _category,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All')),
                    DropdownMenuItem(value: 'Pepper Spray', child: Text('Pepper Spray')),
                    DropdownMenuItem(value: 'Torch', child: Text('Torch')),
                    DropdownMenuItem(value: 'Safety Bracelet', child: Text('Safety Bracelet')),
                    DropdownMenuItem(value: 'GPS Tracker', child: Text('GPS Tracker')),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? 'All'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.72),
                itemBuilder: (_, i) {
                  final p = filtered[i];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.shopping_bag, size: 40),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(p['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('Rating: ${p['rating']}'),
                          Text('Rs. ${p['price']}'),
                          if ((p['rating'] as double) >= 4.5)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: Colors.pink.shade100, borderRadius: BorderRadius.circular(8)),
                              child: const Text('Best for Women', style: TextStyle(fontSize: 11)),
                            ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => launchUrl(Uri.parse(p['url'].toString())),
                              child: const Text('Open'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
