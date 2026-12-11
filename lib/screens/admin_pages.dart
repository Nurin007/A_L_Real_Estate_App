import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/business_info.dart';
import '../data/real_estate_store.dart';
import '../dialogs/real_estate_dialogs.dart';
import '../widgets/shared_widgets.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            eyebrow: 'ADMIN WORKSPACE',
            title: 'Property management dashboard',
            subtitle: 'A quick view of listings, customers, and requests.',
          ),
          const SizedBox(height: 17),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 800 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: columns == 4 ? 1.8 : 1.55,
                children: [
                  StatCard(
                    label: 'Active listings',
                    value: '${store.activeProperties}',
                    icon: Icons.apartment_rounded,
                    onTap: () => store.selectPage(1),
                  ),
                  StatCard(
                    label: 'Customers',
                    value: '${store.customers.length}',
                    icon: Icons.groups_outlined,
                    tint: const Color(0xFF6983A2),
                    onTap: () => store.selectPage(3),
                  ),
                  StatCard(
                    label: 'Property enquiries',
                    value: '${store.inquiries.length}',
                    icon: Icons.mark_email_unread_outlined,
                    tint: AppColors.gold,
                    onTap: () => store.selectPage(2),
                  ),
                  StatCard(
                    label: 'New requests',
                    value: '${store.newRequests}',
                    icon: Icons.inbox_outlined,
                    tint: const Color(0xFFBD6D70),
                    onTap: () => store.selectPage(2),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          SectionHeading(
            title: 'Recent property enquiries',
            action: 'Manage requests',
            onAction: () => store.selectPage(2),
          ),
          const SizedBox(height: 10),
          if (store.inquiries.isEmpty && store.serviceRequests.isEmpty)
            const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No requests yet',
              message:
                  'Customer enquiries and service requests will appear here.',
            )
          else
            ...store.inquiries
                .take(3)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _AdminRequestCard(
                      title: item.propertyTitle,
                      customer: item.customerName,
                      details: item.message,
                      status: item.status,
                    ),
                  ),
                ),
          const SizedBox(height: 14),
          const InfoBanner(
            icon: Icons.admin_panel_settings_outlined,
            text: 'Admin mode is a local project demo. Enforce roles and permissions on a backend before real use.',
          ),
        ],
      ),
    );
  }
}

class ManageListingsPage extends StatelessWidget {
  const ManageListingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(
            title: 'Property listings',
            subtitle: 'Review listings or change their availability.',
            trailing: FilledButton.icon(
              onPressed: () => showAddPropertyDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add property'),
            ),
          ),
          const SizedBox(height: 16),
          ...store.properties.map(
            (property) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          property.imageAsset,
                          width: 82,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              property.title,
                              style: const TextStyle(
                                color: AppColors.forest,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${property.location} · ${property.transactionType} · ${property.formattedPrice}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 5),
                            StatusPill(
                              property.active ? 'Available' : 'Hidden',
                              property.active
                                  ? AppColors.green
                                  : AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: property.active,
                        activeThumbColor: AppColors.green,
                        onChanged: (value) =>
                            store.updatePropertyStatus(property, value),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ManageRequestsPage extends StatelessWidget {
  const ManageRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            title: 'Customer requests',
            subtitle: 'Follow up on property enquiries and service bookings.',
          ),
          const SizedBox(height: 16),
          InfoBanner(
            icon: Icons.chat_outlined,
            text:
                'Demo requests are shared only within this running app. Send request details to the owner on WhatsApp: ${BusinessInfo.requestPhoneNumber}.',
          ),
          const SizedBox(height: 14),
          if (store.inquiries.isEmpty && store.serviceRequests.isEmpty)
            const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No requests to manage',
              message: 'New customer requests will be listed on this page.',
            ),
          ...store.inquiries.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AdminRequestCard(
                title: item.propertyTitle,
                customer: item.customerName,
                details: item.message,
                status: item.status,
                onStatusChanged: (status) =>
                    store.updateInquiryStatus(item, status),
              ),
            ),
          ),
          ...store.serviceRequests.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AdminRequestCard(
                title: item.service,
                customer: item.customerName,
                details: item.details,
                status: item.status,
                onStatusChanged: (status) =>
                    store.updateServiceRequestStatus(item, status),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminRequestCard extends StatelessWidget {
  const _AdminRequestCard({
    required this.title,
    required this.customer,
    required this.details,
    required this.status,
    this.onStatusChanged,
  });

  final String title;
  final String customer;
  final String details;
  final String status;
  final ValueChanged<String>? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.forest,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusPill(
                  status,
                  status == 'New' ? AppColors.gold : AppColors.green,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'From $customer',
              style: const TextStyle(color: AppColors.muted, fontSize: 10),
            ),
            const SizedBox(height: 5),
            Text(
              details,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 11,
                height: 1.4,
              ),
            ),
            if (onStatusChanged != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: DropdownButton<String>(
                  value: status,
                  isDense: true,
                  underline: const SizedBox.shrink(),
                  items: const ['New', 'Contacted', 'Completed']
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) onStatusChanged!(value);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<RealEstateStore>().customers;
    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(
            title: 'Customers',
            subtitle: '${customers.length} demo customer records.',
          ),
          const SizedBox(height: 16),
          ...customers.map(
            (customer) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE7EFE6),
                    child: Icon(Icons.person_outline, color: AppColors.green),
                  ),
                  title: Text(
                    customer.name,
                    style: const TextStyle(
                      color: AppColors.forest,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(customer.email),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const InfoBanner(
            icon: Icons.info_outline_rounded,
            text: 'Customer entries shown here are sample records or accounts entered during this demo session.',
          ),
        ],
      ),
    );
  }
}
