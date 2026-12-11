import 'package:flutter/foundation.dart';

class PropertyListing {
  PropertyListing({
    required this.id,
    required this.title,
    required this.location,
    required this.propertyType,
    required this.transactionType,
    required this.price,
    required this.priceUnit,
    required this.bedrooms,
    required this.bathrooms,
    required this.areaSqft,
    required this.imageAsset,
    this.furnished = false,
    this.active = true,
    this.featured = false,
    this.description = 'Contact our team for details and a viewing.',
    this.additionalImageAssets = const [],
  });

  final String id;
  final String title;
  final String location;
  final String propertyType;
  final String transactionType;
  final int? price;
  final String priceUnit;
  final int bedrooms;
  final int bathrooms;
  final int areaSqft;
  final String imageAsset;
  final bool furnished;
  final bool featured;
  final String description;
  final List<String> additionalImageAssets;
  bool active;

  String get formattedPrice {
    final listingPrice = price;
    return listingPrice == null
        ? 'Contact for price'
        : '৳${_groupDigits(listingPrice)}$priceUnit';
  }
}

String _groupDigits(int value) {
  final digits = value.toString();
  final firstGroup = digits.length % 3;
  if (digits.length <= 3) return digits;
  final groups = <String>[];
  if (firstGroup != 0) groups.add(digits.substring(0, firstGroup));
  for (var index = firstGroup; index < digits.length; index += 3) {
    groups.add(digits.substring(index, index + 3));
  }
  return groups.join(',');
}

class ServiceRequest {
  ServiceRequest({
    required this.id,
    required this.customerName,
    required this.service,
    required this.details,
    required this.createdAt,
    this.status = 'New',
  });

  final String id;
  final String customerName;
  final String service;
  final String details;
  final DateTime createdAt;
  String status;
}

class PropertyInquiry {
  PropertyInquiry({
    required this.id,
    required this.customerName,
    required this.propertyTitle,
    required this.message,
    required this.createdAt,
    this.status = 'New',
  });

  final String id;
  final String customerName;
  final String propertyTitle;
  final String message;
  final DateTime createdAt;
  String status;
}

class CustomerRecord {
  CustomerRecord({required this.name, required this.email});

  final String name;
  final String email;
}

class RealEstateStore extends ChangeNotifier {
  bool isSignedIn = false;
  bool isAdmin = false;
  int selectedPage = 0;
  String propertyFilter = 'All';
  String propertyQuery = '';
  String customerName = '';
  String email = '';

  final List<PropertyListing> properties = [
    PropertyListing(
      id: 'AL-1001',
      title: 'Light-filled family apartment',
      location: 'Zindabazar, Sylhet',
      propertyType: 'Apartment',
      transactionType: 'Rent',
      price: 28000,
      priceUnit: '/month',
      bedrooms: 3,
      bathrooms: 2,
      areaSqft: 1450,
      imageAsset: 'assets/images/apartment_interior.jpg',
      furnished: true,
      featured: true,
      description: 'A bright, furnished family apartment close to shops and daily essentials in central Sylhet.',
    ),
    PropertyListing(
      id: 'AL-1002',
      title: 'Modern home with garden',
      location: 'Tilagor, Sylhet',
      propertyType: 'House',
      transactionType: 'Sale',
      price: 18500000,
      priceUnit: '',
      bedrooms: 4,
      bathrooms: 3,
      areaSqft: 2400,
      imageAsset: 'assets/images/house_exterior.jpg',
      featured: true,
      description: 'A spacious family home with a private garden and convenient access to main roads.',
    ),
    PropertyListing(
      id: 'AL-1003',
      title: 'Furnished city-view flat',
      location: 'Amberkhana, Sylhet',
      propertyType: 'Apartment',
      transactionType: 'Rent',
      price: 35000,
      priceUnit: '/month',
      bedrooms: 2,
      bathrooms: 2,
      areaSqft: 1180,
      imageAsset: 'assets/images/modern_flat.jpg',
      furnished: true,
      description: 'Move-in-ready furnished flat with a comfortable living area and secure building access.',
    ),
    PropertyListing(
      id: 'AL-1004',
      title: 'Ready-to-use office suite',
      location: 'Nayasarak, Sylhet',
      propertyType: 'Commercial',
      transactionType: 'Rent',
      price: 60000,
      priceUnit: '/month',
      bedrooms: 0,
      bathrooms: 1,
      areaSqft: 1700,
      imageAsset: 'assets/images/commercial_space.jpg',
      description: 'Flexible office floor with natural light, lift access, and room for a growing team.',
    ),
    PropertyListing(
      id: 'AL-1005',
      title: 'Contemporary apartment',
      location: 'Shibganj, Sylhet',
      propertyType: 'Apartment',
      transactionType: 'Sale',
      price: 9200000,
      priceUnit: '',
      bedrooms: 3,
      bathrooms: 2,
      areaSqft: 1320,
      imageAsset: 'assets/images/apartment_interior.jpg',
      description: 'A well-planned apartment in a residential neighbourhood, suitable for a first home.',
    ),
    PropertyListing(
      id: 'AL-1006',
      title: 'Furnished two-bedroom home',
      location: 'Upashahar, Sylhet',
      propertyType: 'House',
      transactionType: 'Rent',
      price: 42000,
      priceUnit: '/month',
      bedrooms: 2,
      bathrooms: 2,
      areaSqft: 1260,
      imageAsset: 'assets/images/house_exterior.jpg',
      furnished: true,
      description: 'A furnished rental with practical storage, a calm residential setting, and parking.',
    ),
    PropertyListing(
      id: 'AL-1007',
      title: 'Luxury furnished house rental',
      location: 'Sylhet City, Sylhet',
      propertyType: 'House',
      transactionType: 'Rent',
      price: null,
      priceUnit: '',
      bedrooms: 0,
      bathrooms: 0,
      areaSqft: 0,
      imageAsset: 'assets/images/sylhet_furnished_house_exterior.jpeg',
      additionalImageAssets: const [
        'assets/images/sylhet_furnished_house_interior.png',
      ],
      furnished: true,
      featured: true,
      description: 'A furnished rental in Sylhet City. The Facebook post mentions weekly, monthly, and yearly stays, with modern interiors and a clean, comfortable setting. Contact the owner to confirm price, exact area, and availability.',
    ),
    ..._buildAdditionalDemoProperties(),
  ];

  final List<ServiceRequest> serviceRequests = [];
  final List<PropertyInquiry> inquiries = [];
  final List<CustomerRecord> customers = [
    CustomerRecord(name: 'Samira Ahmed', email: 'samira@example.com'),
    CustomerRecord(name: 'Rahim Uddin', email: 'rahim@example.com'),
  ];
  final Set<String> favoritePropertyIds = {};

  int get activeProperties => properties.where((item) => item.active).length;
  int get newRequests =>
      serviceRequests.where((item) => item.status == 'New').length +
      inquiries.where((item) => item.status == 'New').length;

  void signIn({
    required String name,
    required String emailAddress,
    required bool admin,
  }) {
    customerName = name.trim().isEmpty ? 'Guest Customer' : name.trim();
    email = emailAddress.trim();
    isAdmin = admin;
    isSignedIn = true;
    selectedPage = 0;
    if (!admin &&
        !customers.any((customer) => customer.email == email.toLowerCase())) {
      customers.add(CustomerRecord(name: customerName, email: email));
    }
    notifyListeners();
  }

  void signOut() {
    isSignedIn = false;
    isAdmin = false;
    selectedPage = 0;
    notifyListeners();
  }

  void updateCustomerProfile({
    required String name,
    required String emailAddress,
  }) {
    final oldEmail = email.toLowerCase();
    customerName = name.trim();
    email = emailAddress.trim();
    final customerIndex = customers.indexWhere(
      (customer) => customer.email.toLowerCase() == oldEmail,
    );
    if (customerIndex >= 0) {
      customers[customerIndex] = CustomerRecord(
        name: customerName,
        email: email,
      );
    }
    notifyListeners();
  }

  void selectPage(int page) {
    selectedPage = page;
    notifyListeners();
  }

  void setPropertyFilter(String filter) {
    propertyFilter = filter;
    selectedPage = 1;
    notifyListeners();
  }

  void setPropertyQuery(String query) {
    propertyQuery = query;
    notifyListeners();
  }

  void toggleFavorite(String propertyId) {
    if (!favoritePropertyIds.add(propertyId)) {
      favoritePropertyIds.remove(propertyId);
    }
    notifyListeners();
  }

  void submitInquiry(PropertyListing property, String message) {
    inquiries.insert(
      0,
      PropertyInquiry(
        id: 'INQ-${100 + inquiries.length}',
        customerName: customerName,
        propertyTitle: property.title,
        message: message,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void submitServiceRequest(String service, String details) {
    serviceRequests.insert(
      0,
      ServiceRequest(
        id: 'REQ-${100 + serviceRequests.length}',
        customerName: customerName,
        service: service,
        details: details,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void addProperty(PropertyListing property) {
    properties.insert(0, property);
    notifyListeners();
  }

  void updatePropertyStatus(PropertyListing property, bool active) {
    property.active = active;
    notifyListeners();
  }

  void updateInquiryStatus(PropertyInquiry inquiry, String status) {
    inquiry.status = status;
    notifyListeners();
  }

  void updateServiceRequestStatus(ServiceRequest request, String status) {
    request.status = status;
    notifyListeners();
  }
}

List<PropertyListing> _buildAdditionalDemoProperties() {
  const areas = [
    'Zindabazar',
    'Upashahar',
    'Tilagor',
    'Shibganj',
    'Amberkhana',
    'Subidbazar',
    'Mirabazar',
    'Nayasarak',
    'Akhalia',
    'Kumarpara',
    'Pathantula',
    'South Surma',
  ];
  const houseImages = [
    'assets/images/sample_house_01.jpg',
    'assets/images/sample_house_02.jpg',
    'assets/images/house_exterior.jpg',
  ];
  const apartmentImages = [
    'assets/images/sample_interior_01.jpg',
    'assets/images/sample_interior_02.jpg',
    'assets/images/sample_interior_03.jpg',
    'assets/images/apartment_interior.jpg',
    'assets/images/modern_flat.jpg',
  ];
  final listings = <PropertyListing>[];
  var nextId = 1008;

  for (var index = 0; index < 10; index++) {
    final type = index.isEven ? 'Apartment' : 'House';
    final area = areas[index];
    listings.add(
      PropertyListing(
        id: 'AL-${nextId++}',
        title: index.isEven
            ? 'Family apartment for sale'
            : 'Modern family house for sale',
        location: '$area, Sylhet',
        propertyType: type,
        transactionType: 'Sale',
        price: 8500000 + index * 1250000,
        priceUnit: '',
        bedrooms: 2 + index % 3,
        bathrooms: 1 + index % 2,
        areaSqft: 1100 + index * 120,
        imageAsset: type == 'House'
            ? houseImages[index % houseImages.length]
            : apartmentImages[index % apartmentImages.length],
        featured: index == 0,
        description:
            'Sample $type for sale in $area. Confirm the exact address, price, and availability with the owner.',
      ),
    );
  }

  for (var index = 0; index < 9; index++) {
    final area = areas[(index + 2) % areas.length];
    final type = index.isEven ? 'Apartment' : 'House';
    listings.add(
      PropertyListing(
        id: 'AL-${nextId++}',
        title: index.isEven ? 'City flat for rent' : 'Family house for rent',
        location: '$area, Sylhet',
        propertyType: type,
        transactionType: 'Rent',
        price: 18000 + index * 2500,
        priceUnit: '/month',
        bedrooms: 1 + index % 3,
        bathrooms: 1 + index % 2,
        areaSqft: 760 + index * 90,
        imageAsset: type == 'House'
            ? houseImages[(index + 1) % houseImages.length]
            : apartmentImages[(index + 1) % apartmentImages.length],
        description:
            'Sample unfurnished $type for monthly rent in $area. Confirm rent and availability with the owner.',
      ),
    );
  }

  for (var index = 0; index < 8; index++) {
    final area = areas[(index + 4) % areas.length];
    listings.add(
      PropertyListing(
        id: 'AL-${nextId++}',
        title: 'Furnished apartment for rent',
        location: '$area, Sylhet',
        propertyType: 'Apartment',
        transactionType: 'Rent',
        price: 24000 + index * 3000,
        priceUnit: '/month',
        bedrooms: 1 + index % 3,
        bathrooms: 1 + index % 2,
        areaSqft: 850 + index * 85,
        imageAsset: apartmentImages[(index + 2) % apartmentImages.length],
        furnished: true,
        featured: index == 0,
        description:
            'Sample furnished rental in $area with a ready-to-use living space. Confirm facilities, rent, and availability with the owner.',
      ),
    );
  }

  for (var index = 0; index < 8; index++) {
    final area = areas[(index + 1) % areas.length];
    listings.add(
      PropertyListing(
        id: 'AL-${nextId++}',
        title: 'Residential land plot for sale',
        location: '$area, Sylhet',
        propertyType: 'Land',
        transactionType: 'Sale',
        price: 4200000 + index * 900000,
        priceUnit: '',
        bedrooms: 0,
        bathrooms: 0,
        areaSqft: 1800 + index * 300,
        imageAsset: 'assets/images/sample_land.jpg',
        featured: index == 0,
        description:
            'Sample residential land listing in $area. Verify plot measurements, ownership documents, price, and availability before purchase.',
      ),
    );
  }

  for (var index = 0; index < 8; index++) {
    final area = areas[(index + 5) % areas.length];
    final isRent = index.isOdd;
    listings.add(
      PropertyListing(
        id: 'AL-${nextId++}',
        title: index.isEven ? 'Commercial office space' : 'Shop space for rent',
        location: '$area, Sylhet',
        propertyType: 'Commercial',
        transactionType: isRent ? 'Rent' : 'Sale',
        price: isRent ? 35000 + index * 7000 : 12000000 + index * 1800000,
        priceUnit: isRent ? '/month' : '',
        bedrooms: 0,
        bathrooms: 1,
        areaSqft: 900 + index * 140,
        imageAsset: index.isEven
            ? 'assets/images/commercial_space.jpg'
            : apartmentImages[index % apartmentImages.length],
        featured: index == 0,
        description:
            'Sample commercial space in $area for ${isRent ? 'rent' : 'sale'}. Confirm permitted use, price, and availability with the owner.',
      ),
    );
  }

  return listings;
}
