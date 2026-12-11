import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_theme.dart';
import '../core/business_info.dart';
import '../data/real_estate_store.dart';

Future<void> _openLocationOnMap(BuildContext context, String location) async {
  final uri = Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': location,
  });
  final launched = await launchUrl(uri);
  if (!launched && context.mounted) {
    showMessage(context, 'Could not open Google Maps.');
  }
}

Future<void> showPropertyDetails(
  BuildContext context,
  PropertyListing property,
) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      contentPadding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _PropertyPhotoGallery(
                imageAssets: [
                  property.imageAsset,
                  ...property.additionalImageAssets,
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.formattedPrice,
                      style: const TextStyle(
                        color: AppColors.forest,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      property.title,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${property.location} · ${property.propertyType} · ${property.transactionType}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 16,
                      runSpacing: 10,
                      children: [
                        if (property.bedrooms > 0)
                          _DetailFeature(
                            Icons.bed_outlined,
                            '${property.bedrooms} bedrooms',
                          ),
                        if (property.bathrooms > 0)
                          _DetailFeature(
                            Icons.bathtub_outlined,
                            '${property.bathrooms} bathrooms',
                          ),
                        if (property.areaSqft > 0)
                          _DetailFeature(
                            Icons.square_foot_rounded,
                            '${property.areaSqft} sqft',
                          ),
                        if (property.furnished)
                          const _DetailFeature(
                            Icons.chair_alt_outlined,
                            'Furnished',
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      property.description,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _openLocationOnMap(
                        dialogContext,
                        '${property.location}, Sylhet, Bangladesh',
                      ),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Search area on Google Maps'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(dialogContext);
            showPropertyInquiry(context, property);
          },
          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
          label: const Text('Ask about this property'),
        ),
      ],
    ),
  );
}

class _PropertyPhotoGallery extends StatefulWidget {
  const _PropertyPhotoGallery({required this.imageAssets});

  final List<String> imageAssets;

  @override
  State<_PropertyPhotoGallery> createState() => _PropertyPhotoGalleryState();
}

class _PropertyPhotoGalleryState extends State<_PropertyPhotoGallery> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 230,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: widget.imageAssets.length,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (context, index) => Image.asset(
              widget.imageAssets[index],
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Icon(Icons.home_work_outlined, size: 52)),
            ),
          ),
          if (widget.imageAssets.length > 1)
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${_currentPage + 1}/${widget.imageAssets.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailFeature extends StatelessWidget {
  const _DetailFeature(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppColors.green),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 11)),
    ],
  );
}

Future<void> showPropertyInquiry(
  BuildContext context,
  PropertyListing property,
) async {
  final formKey = GlobalKey<FormState>();
  var message = 'I would like to know more and arrange a viewing.';
  final store = context.read<RealEstateStore>();
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Property enquiry'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              property.title,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: message,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Your message',
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().length < 8
                  ? 'Please add a short message'
                  : null,
              onSaved: (value) => message = value?.trim() ?? '',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            formKey.currentState!.save();
            store.submitInquiry(property, message);
            Navigator.pop(dialogContext);
            final whatsappOpened = await launchUrl(
              BusinessInfo.requestWhatsAppUri(
                'New property enquiry for A L Real Estate Service'
                '\nCustomer: ${store.customerName}'
                '\nEmail: ${store.email}'
                '\nProperty: ${property.title}'
                '\nLocation: ${property.location}'
                '\nMessage: $message',
              ),
            );
            if (!context.mounted) return;
            showMessage(
              context,
              whatsappOpened
                  ? 'Enquiry saved. Press Send in WhatsApp to message ${BusinessInfo.requestPhoneNumber}.'
                  : 'Enquiry saved. WhatsApp did not open; call ${BusinessInfo.requestPhoneNumber}.',
            );
          },
          child: const Text('Send enquiry'),
        ),
      ],
    ),
  );
}

Future<void> showServiceRequestDialog(
  BuildContext context,
  String service,
) async {
  final formKey = GlobalKey<FormState>();
  var details = '';
  final store = context.read<RealEstateStore>();
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(service),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Tell us what you need',
                hintText: 'Area, date, size, or other details',
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().length < 5
                  ? 'Please add a few details'
                  : null,
              onSaved: (value) => details = value?.trim() ?? '',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            formKey.currentState!.save();
            store.submitServiceRequest(service, details);
            Navigator.pop(dialogContext);
            final whatsappOpened = await launchUrl(
              BusinessInfo.requestWhatsAppUri(
                'New service request for A L Real Estate Service'
                '\nCustomer: ${store.customerName}'
                '\nEmail: ${store.email}'
                '\nService: $service'
                '\nDetails: $details',
              ),
            );
            if (!context.mounted) return;
            showMessage(
              context,
              whatsappOpened
                  ? 'Request saved. Press Send in WhatsApp to message ${BusinessInfo.requestPhoneNumber}.'
                  : 'Request saved. WhatsApp did not open; call ${BusinessInfo.requestPhoneNumber}.',
            );
          },
          child: const Text('Send request'),
        ),
      ],
    ),
  );
}

Future<void> showAddPropertyDialog(BuildContext context) async {
  final formKey = GlobalKey<FormState>();
  var title = '';
  var location = 'Sylhet';
  var priceText = '';
  var transaction = 'Rent';
  var type = 'Apartment';
  final store = context.read<RealEstateStore>();

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Add a property listing'),
        content: SizedBox(
          width: 460,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: title,
                    decoration: const InputDecoration(
                      labelText: 'Listing title',
                    ),
                    validator: _requiredText,
                    onSaved: (value) => title = value?.trim() ?? '',
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: location,
                    decoration: const InputDecoration(
                      labelText: 'Area / location',
                    ),
                    validator: _requiredText,
                    onSaved: (value) => location = value?.trim() ?? '',
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Price in BDT',
                    ),
                    validator: (value) {
                      final price = int.tryParse(value ?? '');
                      return price == null || price <= 0
                          ? 'Enter a valid price'
                          : null;
                    },
                    onSaved: (value) => priceText = value?.trim() ?? '',
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: transaction,
                    decoration: const InputDecoration(
                      labelText: 'Listing type',
                    ),
                    items: const ['Rent', 'Sale']
                        .map(
                          (item) =>
                              DropdownMenuItem(value: item, child: Text(item)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => transaction = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    decoration: const InputDecoration(
                      labelText: 'Property category',
                    ),
                    items: const ['Apartment', 'House', 'Commercial', 'Land']
                        .map(
                          (item) =>
                              DropdownMenuItem(value: item, child: Text(item)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => type = value);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              formKey.currentState!.save();
              final image = switch (type) {
                'Commercial' => 'assets/images/commercial_space.jpg',
                'House' => 'assets/images/house_exterior.jpg',
                'Land' => 'assets/images/sample_land.jpg',
                _ => 'assets/images/apartment_interior.jpg',
              };
              store.addProperty(
                PropertyListing(
                  id: 'AL-${1001 + store.properties.length}',
                  title: title,
                  location: location,
                  propertyType: type,
                  transactionType: transaction,
                  price: int.parse(priceText),
                  priceUnit: transaction == 'Rent' ? '/month' : '',
                  bedrooms: type == 'Commercial' || type == 'Land' ? 0 : 2,
                  bathrooms: type == 'Land' ? 0 : 1,
                  areaSqft: 1000,
                  imageAsset: image,
                  description: 'New listing added by the administrator.',
                ),
              );
              Navigator.pop(dialogContext);
              showMessage(context, 'Property listing added.');
            },
            child: const Text('Add listing'),
          ),
        ],
      ),
    ),
  );
}

Future<void> showBusinessContact(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(BusinessInfo.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Location'),
            const SizedBox(height: 3),
            const Text(
              BusinessInfo.location,
              style: TextStyle(
                color: AppColors.forest,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton.icon(
              onPressed: () =>
                  _openLocationOnMap(dialogContext, BusinessInfo.location),
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const Text('Show on Google Maps'),
            ),
            const SizedBox(height: 15),
            const Text('Call the owner'),
            for (final phoneNumber in BusinessInfo.phoneNumbers)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.call_outlined,
                  color: AppColors.green,
                ),
                title: SelectableText(phoneNumber),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () async {
                  final launched = await launchUrl(
                    Uri(scheme: 'tel', path: phoneNumber.replaceAll(' ', '')),
                  );
                  if (!launched && dialogContext.mounted) {
                    showMessage(dialogContext, 'Could not open the phone app.');
                  }
                },
              ),
            const SizedBox(height: 8),
            const Text('Facebook page'),
            const SizedBox(height: 3),
            const SelectableText(
              BusinessInfo.facebookPage,
              style: TextStyle(color: AppColors.green, fontSize: 12),
            ),
            const SizedBox(height: 12),
            const Text(
              'The confirmed address is Sylhet, Bangladesh. A street address was not available in the public page preview.',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Future<void> showNotifications(BuildContext context) async {
  final store = context.read<RealEstateStore>();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                color: AppColors.forest,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.home_work_outlined,
                color: AppColors.green,
              ),
              title: const Text('Welcome to A L Real Estate Service'),
              subtitle: Text(
                store.isAdmin
                    ? 'Review new property enquiries and service requests.'
                    : 'Browse listings and contact us about a property.',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String? _requiredText(String? value) =>
    value == null || value.trim().isEmpty ? 'This field is required' : null;

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
