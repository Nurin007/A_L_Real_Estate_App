import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/real_estate_store.dart';
import '../widgets/property_card.dart';
import '../widgets/shared_widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    final listings = store.properties
        .where((property) => property.active)
        .where((property) => property.featured)
        .toList();

    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HomeHero(
            name: store.customerName.split(' ').first,
            controller: _searchController,
            onSearch: (query) {
              store.setPropertyQuery(query);
              store.selectPage(1);
            },
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final count = constraints.maxWidth > 760 ? 4 : 2;
              return GridView.count(
                crossAxisCount: count,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: count == 4 ? 1.9 : 1.65,
                children: [
                  StatCard(
                    label: 'Available properties',
                    value: '${store.activeProperties}',
                    icon: Icons.apartment_rounded,
                    onTap: () => store.selectPage(1),
                  ),
                  StatCard(
                    label: 'Saved homes',
                    value: '${store.favoritePropertyIds.length}',
                    icon: Icons.favorite_border_rounded,
                    tint: const Color(0xFFBD6D70),
                    onTap: () => store.selectPage(3),
                  ),
                  StatCard(
                    label: 'My enquiries',
                    value: '${store.inquiries.length}',
                    icon: Icons.mark_email_unread_outlined,
                    tint: AppColors.gold,
                    onTap: () => store.selectPage(4),
                  ),
                  StatCard(
                    label: 'Service requests',
                    value: '${store.serviceRequests.length}',
                    icon: Icons.handyman_outlined,
                    tint: const Color(0xFF6983A2),
                    onTap: () => store.selectPage(4),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          const SectionHeading(title: 'Find the right property'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              for (final filter in [
                'Buy',
                'Rent',
                'Furnished',
                'Commercial',
                'Land',
              ])
                ActionChip(
                  avatar: Icon(
                    _filterIcon(filter),
                    color: AppColors.green,
                    size: 16,
                  ),
                  label: Text(filter),
                  onPressed: () => store.setPropertyFilter(filter),
                ),
            ],
          ),
          const SizedBox(height: 23),
          SectionHeading(
            title: 'Featured in Sylhet',
            action: 'Browse all properties',
            onAction: () => store.selectPage(1),
          ),
          const SizedBox(height: 11),
          if (listings.isEmpty)
            const EmptyState(
              icon: Icons.home_work_outlined,
              title: 'No featured properties right now',
              message: 'Browse all listings to see available homes and spaces.',
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 900
                    ? 3
                    : constraints.maxWidth > 580
                    ? 2
                    : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: listings.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: columns == 1 ? .9 : .82,
                  ),
                  itemBuilder: (context, index) {
                    final property = listings[index];
                    return PropertyCard(
                      property: property,
                      isFavorite: store.favoritePropertyIds.contains(
                        property.id,
                      ),
                      onFavorite: () => store.toggleFavorite(property.id),
                    );
                  },
                );
              },
            ),
          const SizedBox(height: 24),
          const SectionHeading(title: 'More ways we can help'),
          const SizedBox(height: 11),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ServiceShortcut(
                icon: Icons.chair_alt_outlined,
                label: 'Furnished rentals',
                onTap: () => store.setPropertyFilter('Furnished'),
              ),
              _ServiceShortcut(
                icon: Icons.business_outlined,
                label: 'Commercial spaces',
                onTap: () => store.setPropertyFilter('Commercial'),
              ),
              _ServiceShortcut(
                icon: Icons.local_shipping_outlined,
                label: 'House moving',
                onTap: () => store.selectPage(2),
              ),
              _ServiceShortcut(
                icon: Icons.directions_car_outlined,
                label: 'Monthly car rental',
                onTap: () => store.selectPage(2),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const InfoBanner(
            icon: Icons.location_on_outlined,
            text: 'This 50-listing catalog is a demo. Confirm current availability, prices, and exact addresses with the owner before arranging a visit.',
          ),
        ],
      ),
    );
  }

  IconData _filterIcon(String filter) => switch (filter) {
    'Buy' => Icons.key_outlined,
    'Rent' => Icons.home_work_outlined,
    'Furnished' => Icons.chair_alt_outlined,
    'Land' => Icons.landscape_outlined,
    _ => Icons.business_outlined,
  };
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.name,
    required this.controller,
    required this.onSearch,
  });

  final String name;
  final TextEditingController controller;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.forest, Color(0xFF315B47)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR NEXT MOVE STARTS HERE',
                style: TextStyle(
                  color: Color(0xFFE4CB91),
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                'Welcome, $name',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Find a home, a business space, or a service in Sylhet.',
                style: TextStyle(color: Color(0xFFE1E9DD), fontSize: 12),
              ),
              const SizedBox(height: 17),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: TextField(
                  controller: controller,
                  onSubmitted: onSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search by area, property type, or keyword',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'Search properties',
                      onPressed: () => onSearch(controller.text),
                      icon: const Icon(Icons.arrow_forward_rounded),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          );
          if (constraints.maxWidth < 650) return content;
          return Row(
            children: [
              Expanded(flex: 4, child: content),
              const SizedBox(width: 14),
              Expanded(
                child: Image.asset(
                  'assets/images/al_real_estate_logo.jpg',
                  height: 150,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceShortcut extends StatelessWidget {
  const _ServiceShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.forest,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
