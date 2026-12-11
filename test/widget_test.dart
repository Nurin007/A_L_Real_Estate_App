import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:al_real_estate_service/app.dart';
import 'package:al_real_estate_service/core/business_info.dart';
import 'package:al_real_estate_service/data/real_estate_store.dart';
import 'package:al_real_estate_service/dialogs/real_estate_dialogs.dart';
import 'package:al_real_estate_service/widgets/property_card.dart';

Widget _testApp(RealEstateStore store) {
  return ChangeNotifierProvider.value(
    value: store,
    child: const RealEstateApp(),
  );
}

Future<void> _pumpTestApp(WidgetTester tester, RealEstateStore store) async {
  await tester.pumpWidget(_testApp(store));
  await tester.pumpAndSettle();
}

void main() {
  test(
    'demo catalogue contains 50 listings with bundled photos and land',
    () async {
      final store = RealEstateStore();
      final landPlots = store.properties
          .where((property) => property.propertyType == 'Land')
          .toList();

      expect(store.activeProperties, 50);
      expect(landPlots, hasLength(8));
      for (final property in store.properties) {
        await rootBundle.load(property.imageAsset);
        for (final imageAsset in property.additionalImageAssets) {
          await rootBundle.load(imageAsset);
        }
      }
    },
  );

  testWidgets('welcome animation appears before login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp(RealEstateStore()));

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('A L Real Estate Service'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);

    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('welcome animation appears again after app resumes', (
    WidgetTester tester,
  ) async {
    await _pumpTestApp(tester, RealEstateStore());
    expect(find.text('Welcome back'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('login appears before the property dashboard', (
    WidgetTester tester,
  ) async {
    await _pumpTestApp(tester, RealEstateStore());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Explore properties'), findsNothing);
  });

  testWidgets('valid customer login opens the real estate home', (
    WidgetTester tester,
  ) async {
    await _pumpTestApp(tester, RealEstateStore());

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'customer@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text('Find a home, a business space, or a service in Sylhet.'),
      findsOneWidget,
    );
    expect(find.text('Featured in Sylhet'), findsOneWidget);
  });

  testWidgets('home summary cards navigate to their matching pages', (
    WidgetTester tester,
  ) async {
    final store = RealEstateStore()
      ..signIn(
        name: 'Test Customer',
        emailAddress: 'customer@example.com',
        admin: false,
      );
    await _pumpTestApp(tester, store);

    await tester.tap(find.text('Available properties'));
    await tester.pumpAndSettle();
    expect(find.text('Explore properties'), findsOneWidget);

    store.selectPage(0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved homes'));
    await tester.pumpAndSettle();
    expect(find.text('Saved properties'), findsOneWidget);

    store.selectPage(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('My enquiries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My enquiries'));
    await tester.pumpAndSettle();
    expect(find.text('My enquiries & requests'), findsOneWidget);

    store.selectPage(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Service requests'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Service requests'));
    await tester.pumpAndSettle();
    expect(find.text('My enquiries & requests'), findsOneWidget);
  });

  testWidgets('admin summary cards open their matching pages', (
    WidgetTester tester,
  ) async {
    final store = RealEstateStore()
      ..signIn(name: 'Admin', emailAddress: 'admin@example.com', admin: true);
    await _pumpTestApp(tester, store);

    await tester.ensureVisible(find.text('Active listings'));
    await tester.tap(find.text('Active listings'));
    await tester.pumpAndSettle();
    expect(store.selectedPage, 1);

    store.selectPage(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Customers'));
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    expect(store.selectedPage, 3);

    store.selectPage(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Property enquiries'));
    await tester.tap(find.text('Property enquiries'));
    await tester.pumpAndSettle();
    expect(store.selectedPage, 2);

    store.selectPage(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('New requests'));
    await tester.tap(find.text('New requests'));
    await tester.pumpAndSettle();
    expect(store.selectedPage, 2);
  });

  testWidgets('customer request appears in admin inbox with owner number', (
    WidgetTester tester,
  ) async {
    final store = RealEstateStore()
      ..signIn(
        name: 'Test Customer',
        emailAddress: 'customer@example.com',
        admin: false,
      )
      ..submitServiceRequest('House moving', 'Need to move next week.');
    store.signIn(name: 'Admin', emailAddress: 'admin@example.com', admin: true);
    store.selectPage(2);
    await _pumpTestApp(tester, store);

    expect(find.text('Customer requests'), findsOneWidget);
    expect(find.text('Need to move next week.'), findsOneWidget);
    expect(
      find.textContaining(BusinessInfo.requestPhoneNumber),
      findsOneWidget,
    );
  });

  test('owner WhatsApp link targets the supplied phone number', () {
    final uri = BusinessInfo.requestWhatsAppUri('New service request');

    expect(uri.host, 'wa.me');
    expect(uri.path, '/${BusinessInfo.requestWhatsAppNumber}');
    expect(uri.queryParameters['text'], 'New service request');
  });

  testWidgets('land filter shows land listings', (WidgetTester tester) async {
    final store = RealEstateStore()
      ..signIn(
        name: 'Test Customer',
        emailAddress: 'customer@example.com',
        admin: false,
      )
      ..setPropertyFilter('Land');
    await _pumpTestApp(tester, store);

    expect(find.text('8 properties available'), findsOneWidget);
    expect(find.text('Residential land plot for sale'), findsWidgets);
  });

  testWidgets('login form rejects invalid email and short password', (
    WidgetTester tester,
  ) async {
    await _pumpTestApp(tester, RealEstateStore());

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(find.text('Explore properties'), findsNothing);
  });

  testWidgets('property card shows its listing description', (
    WidgetTester tester,
  ) async {
    final property = RealEstateStore().properties.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 350,
              height: 390,
              child: PropertyCard(property: property),
            ),
          ),
        ),
      ),
    );

    expect(find.text(property.description), findsOneWidget);
    expect(find.text(property.location), findsOneWidget);
  });

  testWidgets('business contact dialog shows both owner phone numbers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showBusinessContact(context),
              child: const Text('Contact'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Contact'));
    await tester.pumpAndSettle();

    expect(find.text('01728645251'), findsOneWidget);
    expect(find.text('+880 1728-955931'), findsOneWidget);
    expect(find.text('Show on Google Maps'), findsOneWidget);
  });

  testWidgets('property details provide a Google Maps area search', (
    WidgetTester tester,
  ) async {
    final property = RealEstateStore().properties.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showPropertyDetails(context, property),
              child: const Text('Details'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();

    expect(find.text('Search area on Google Maps'), findsOneWidget);
  });

  testWidgets('Facebook furnished rental shows its photos and unknown price', (
    WidgetTester tester,
  ) async {
    final property = RealEstateStore().properties.singleWhere(
      (listing) => listing.id == 'AL-1007',
    );
    expect(property.formattedPrice, 'Contact for price');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 390,
              child: PropertyCard(property: property),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Contact for price'), findsOneWidget);
    expect(find.textContaining('0 bath'), findsNothing);
    expect(find.textContaining('0 sqft'), findsNothing);

    await tester.tap(find.byType(PropertyCard));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
  });

  test('store toggles favourites and signs users out', () {
    final store = RealEstateStore();
    final listing = store.properties.first;

    store.toggleFavorite(listing.id);
    expect(store.favoritePropertyIds, contains(listing.id));

    store.signIn(
      name: 'Test Customer',
      emailAddress: 'test@example.com',
      admin: false,
    );
    expect(store.isSignedIn, isTrue);
    expect(store.customerName, 'Test Customer');

    store.signOut();
    expect(store.isSignedIn, isFalse);
  });
}
