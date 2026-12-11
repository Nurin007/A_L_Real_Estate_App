import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/real_estate_store.dart';
import '../dialogs/real_estate_dialogs.dart';
import '../widgets/property_card.dart';
import '../widgets/shared_widgets.dart';

class PropertiesPage extends StatefulWidget {
  const PropertiesPage({super.key});

  @override
  State<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends State<PropertiesPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<RealEstateStore>().propertyQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    final query = store.propertyQuery.trim().toLowerCase();
    final filtered = store.properties.where((property) {
      if (!property.active) return false;
      final matchesQuery =
          query.isEmpty ||
          property.title.toLowerCase().contains(query) ||
          property.location.toLowerCase().contains(query) ||
          property.propertyType.toLowerCase().contains(query);
      final matchesFilter = switch (store.propertyFilter) {
        'Buy' => property.transactionType == 'Sale',
        'Rent' => property.transactionType == 'Rent',
        'Furnished' => property.furnished,
        'Commercial' => property.propertyType == 'Commercial',
        'Land' => property.propertyType == 'Land',
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(
            title: 'Explore properties',
            subtitle: 'Homes, rentals, and commercial spaces across Sylhet.',
            trailing: OutlinedButton.icon(
              onPressed: () =>
                  showServiceRequestDialog(context, 'Sell or list a property'),
              icon: const Icon(Icons.add_home_work_outlined, size: 18),
              label: const Text('List your property'),
            ),
          ),
          const SizedBox(height: 17),
          TextField(
            controller: _searchController,
            onChanged: store.setPropertyQuery,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: 'Search by area, type, or property name',
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        store.setPropertyQuery('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 13),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in [
                  'All',
                  'Buy',
                  'Rent',
                  'Furnished',
                  'Commercial',
                  'Land',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: store.propertyFilter == filter,
                      onSelected: (_) => store.setPropertyFilter(filter),
                      selectedColor: const Color(0xFFE7EFE6),
                      labelStyle: TextStyle(
                        color: store.propertyFilter == filter
                            ? AppColors.forest
                            : AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${filtered.length} properties available',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matching properties',
              message: 'Try another area or filter, or contact us for help.',
            )
          else
            _PropertyGrid(properties: filtered),
          const SizedBox(height: 15),
          const InfoBanner(
            icon: Icons.verified_user_outlined,
            text: 'Listing details are sample data for this project demo. Contact the service team to confirm availability and pricing.',
          ),
        ],
      ),
    );
  }
}

class _PropertyGrid extends StatelessWidget {
  const _PropertyGrid({required this.properties});
  final List<PropertyListing> properties;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 900
            ? 3
            : constraints.maxWidth > 580
            ? 2
            : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: properties.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: columns == 1 ? .9 : .82,
          ),
          itemBuilder: (context, index) {
            final property = properties[index];
            return PropertyCard(
              property: property,
              isFavorite: store.favoritePropertyIds.contains(property.id),
              onFavorite: () => store.toggleFavorite(property.id),
            );
          },
        );
      },
    );
  }
}

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  static const _services = [
    (
      'Furnished house rental',
      'Move-in-ready furnished houses and flats for short or long stays.',
      Icons.chair_alt_outlined,
    ),
    (
      'Commercial spaces',
      'Find offices, shops, and business spaces for rent or sale.',
      Icons.business_outlined,
    ),
    (
      'House & flat moving',
      'Request help planning a home or apartment move.',
      Icons.local_shipping_outlined,
    ),
    (
      'Monthly car rental',
      'Ask about a vehicle and a monthly rental plan.',
      Icons.directions_car_outlined,
    ),
    (
      'Buy, rent, or sell',
      'Get help with a property search, viewing, or listing.',
      Icons.key_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<RealEstateStore>().serviceRequests;
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            title: 'Real estate services',
            subtitle: 'Request local support for property, moving, and vehicle rental.',
          ),
          const SizedBox(height: 16),
          ..._services.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: _ServiceCard(
                title: service.$1,
                description: service.$2,
                icon: service.$3,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeading(title: 'Your service requests'),
          const SizedBox(height: 9),
          if (requests.isEmpty)
            const EmptyState(
              icon: Icons.handyman_outlined,
              title: 'No service requests yet',
              message: 'Choose a service above to tell us what you need.',
            )
          else
            ...requests.map(
              (request) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _RequestTile(
                  title: request.service,
                  subtitle: request.details,
                  status: request.status,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                color: const Color(0xFFF4EFE4),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: AppColors.forest),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.forest,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Request $title',
              onPressed: () => showServiceRequestDialog(context, title),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    final favorites = store.properties
        .where(
          (property) =>
              property.active &&
              store.favoritePropertyIds.contains(property.id),
        )
        .toList();
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            title: 'Saved properties',
            subtitle: 'Keep your preferred homes and spaces together.',
          ),
          const SizedBox(height: 16),
          if (favorites.isEmpty)
            const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No saved properties',
              message: 'Tap the heart on a property card to add it to your favourites.',
            )
          else
            _PropertyGrid(properties: favorites),
        ],
      ),
    );
  }
}

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    final noActivity = store.inquiries.isEmpty && store.serviceRequests.isEmpty;
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            title: 'My enquiries & requests',
            subtitle: 'Review the property enquiries and service requests you have sent.',
          ),
          const SizedBox(height: 16),
          if (noActivity)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Nothing submitted yet',
              message:
                  'Ask about a property or request a service to see it here.',
            ),
          ...store.inquiries.map(
            (inquiry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RequestTile(
                title: inquiry.propertyTitle,
                subtitle: inquiry.message,
                status: inquiry.status,
                icon: Icons.home_work_outlined,
              ),
            ),
          ),
          ...store.serviceRequests.map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RequestTile(
                title: request.service,
                subtitle: request.details,
                status: request.status,
                icon: Icons.handyman_outlined,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({
    required this.title,
    required this.subtitle,
    required this.status,
    this.icon = Icons.receipt_long_outlined,
  });

  final String title;
  final String subtitle;
  final String status;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.green),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.forest,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.muted, fontSize: 10),
        ),
        trailing: StatusPill(
          status,
          status == 'New' ? AppColors.gold : AppColors.green,
        ),
      ),
    );
  }
}

class CustomerProfilePage extends StatefulWidget {
  const CustomerProfilePage({super.key});

  @override
  State<CustomerProfilePage> createState() => _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final store = context.read<RealEstateStore>();
    _nameController = TextEditingController(text: store.customerName);
    _emailController = TextEditingController(text: store.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            title: 'My profile',
            subtitle: 'Your customer account and local service contact.',
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFFE7EFE6),
                      child: Text(
                        store.customerName.isEmpty
                            ? 'C'
                            : store.customerName[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.forest,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Full name'),
                      validator: (value) =>
                          value == null || value.trim().length < 2
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 11),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                      ),
                      validator: (value) =>
                          value == null ||
                              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(value.trim())
                          ? 'Enter a valid email address'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          store.updateCustomerProfile(
                            name: _nameController.text,
                            emailAddress: _emailController.text,
                          );
                          showMessage(
                            context,
                            'Profile updated for this demo.',
                          );
                        },
                        child: const Text('Save profile'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const InfoBanner(
            icon: Icons.location_on_outlined,
            text: 'A L Real Estate Service is based in Sylhet city. The Facebook public preview does not show a more specific street address.',
          ),
          const SizedBox(height: 12),
          const InfoBanner(
            icon: Icons.info_outline_rounded,
            text: 'This demo profile is stored in memory only. Use a secure backend before storing real customer information.',
          ),
        ],
      ),
    );
  }
}
