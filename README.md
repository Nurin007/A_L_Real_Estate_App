# A L Real Estate Service

A responsive Flutter prototype for property search and real-estate services in
Sylhet, Bangladesh. It starts at a login/register screen and provides separate
customer and admin demo workspaces.

## Run

```powershell
flutter pub get
flutter run -d chrome
```

To build an Android APK:

```powershell
flutter build apk --release
```

APK output: `build\app\outputs\flutter-apk\app-release.apk`.

## Project layout

```text
lib/
├── main.dart
├── app.dart
├── core/app_theme.dart
├── data/real_estate_store.dart
├── dialogs/real_estate_dialogs.dart
├── screens/
│   ├── login_page.dart
│   ├── home_page.dart
│   ├── customer_pages.dart
│   └── admin_pages.dart
└── widgets/
    ├── property_card.dart
    └── shared_widgets.dart

assets/images/
├── al_real_estate_logo.jpg
├── house_exterior.jpg
├── apartment_interior.jpg
├── modern_flat.jpg
├── commercial_space.jpg
├── sylhet_furnished_house_exterior.jpeg
├── sylhet_furnished_house_interior.png
├── sample_house_01.jpg
├── sample_house_02.jpg
├── sample_interior_01.jpg
├── sample_interior_02.jpg
├── sample_interior_03.jpg
└── sample_land.jpg
```

## Features in this demo

- Login and customer registration forms with validation
- Animated welcome screen on app launch and when returning from the background
- Buy/sale, rent, furnished, and commercial listing filters
- Property details, search, favourites, and property enquiries
- Furnished rentals, commercial spaces, moving, and monthly car-rental requests
- Customer activity and profile screens
- Admin dashboard, listing visibility/addition, customer list, and request status

## Demo and business information

Authentication and app data are in-memory demonstrations; the login form
accepts validated email/password input but does not contact an authentication
server. Use a secure backend before handling real accounts or customer records.
Customer requests appear in the admin inbox while the same app is running.
Submitting an enquiry or service request opens a prefilled WhatsApp message to
`01728645251`; the customer must press Send in WhatsApp. A backend is required
to share requests between different devices or keep them after the app closes.

The Facebook page preview identifies **A L Real Estate Service** and describes
its service area as Sylhet city. The app uses that public profile image as its
logo and displays **Sylhet, Bangladesh**. The owner-provided phone numbers are
available as call links in the business contact dialog. No exact street address
was available in the public preview.

- Facebook page: <https://www.facebook.com/share/1A1LMip5U8/>
- Owner phone numbers: `01728645251`, `+880 1728-955931`
- The luxury furnished rental is based on the public Facebook post and its
  supplied photos. Its price, exact property address, and current availability
  are not shown in that post and should be confirmed with the owner.
- The catalogue contains 50 entries; except for the Facebook-post-based
  furnished rental, listings and their prices are sample data for demonstration.
- Other sample property photos are local Unsplash images.
