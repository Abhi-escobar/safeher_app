import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/safeher_app_bar.dart';

class SafetyStoreScreen extends StatefulWidget {
  const SafetyStoreScreen({super.key});

  @override
  State<SafetyStoreScreen> createState() => _SafetyStoreScreenState();
}

class _SafetyStoreScreenState extends State<SafetyStoreScreen> {
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Protection',
    'Lighting',
    'Wearable',
    'Alert',
    'Tracking',
  ];

  Future<void> _launchAffiliateUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open link: $url')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching URL: $e')),
        );
      }
    }
  }

  IconData _getProductIcon(String iconName) {
    switch (iconName) {
      case 'spray':
        return Icons.water_drop_rounded;
      case 'flashlight':
        return Icons.flashlight_on_rounded;
      case 'bracelet':
        return Icons.watch_rounded;
      case 'whistle':
        return Icons.surround_sound_rounded;
      case 'gps':
        return Icons.track_changes_rounded;
      default:
        return Icons.shopping_bag_rounded;
    }
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final name = product['name'] as String;
    final category = product['category'] as String;
    final rating = product['rating'] as double;
    final price = product['price'] as int;
    final isFast = product['fastDelivery'] as bool;
    final platform = product['platform'] as String;
    final url = product['url'] as String;
    final iconName = product['icon'] as String;
    final colorVal = product['color'] as int;
    final primaryColor = Color(colorVal);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left stylized icon visual representing image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Icon(
                  _getProductIcon(iconName),
                  color: primaryColor,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Middle product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EBF8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          category,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppConstants.primaryDark,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Rating Badge
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            rating.toString(),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: const Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹$price',
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: AppConstants.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isFast)
                        Row(
                          children: [
                            const Icon(Icons.bolt_rounded, color: Colors.orange, size: 14),
                            Text(
                              'Fast Delivery',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.orange,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Buy Button Link
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: platform == 'Amazon'
                            ? const Color(0xFFFF9900)
                            : const Color(0xFF2874F0),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        elevation: 0,
                      ),
                      onPressed: () => _launchAffiliateUrl(url),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: Text(
                        'Buy on $platform',
                        style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _selectedCategory == 'All'
        ? AppConstants.storeProducts
        : AppConstants.storeProducts
            .where((p) => p['category'] == _selectedCategory)
            .toList();

    return Scaffold(
      appBar: const SafeHerAppBar(title: 'Approved Safety Store'),
      body: SafeArea(
        child: Column(
          children: [
            // Top informative subtitle banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppConstants.primaryLight.withOpacity(0.08),
                border: Border(
                  bottom: BorderSide(color: AppConstants.primaryLight.withOpacity(0.15)),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: AppConstants.primary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Curated high-quality self-defense tools & active trackers.',
                      style: AppTextStyles.bodySmall.copyWith(color: AppConstants.primaryDark),
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Categories Scroll
            SizedBox(
              height: 54,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) setState(() => _selectedCategory = cat);
                      },
                      showCheckmark: false,
                      selectedColor: AppConstants.primary,
                      labelStyle: AppTextStyles.labelSmall.copyWith(
                        color: isSelected ? Colors.white : const Color(0xFF1A1A2E),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Products list view
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  return _buildProductCard(filteredProducts[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
