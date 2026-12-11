import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'data/real_estate_store.dart';
import 'dialogs/real_estate_dialogs.dart';
import 'screens/admin_pages.dart';
import 'screens/customer_pages.dart';
import 'screens/home_page.dart';
import 'screens/login_page.dart';
import 'screens/welcome_splash.dart';

class RealEstateApp extends StatelessWidget {
  const RealEstateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'A L Real Estate Service',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          primary: AppColors.green,
          secondary: AppColors.gold,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: AppColors.canvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.ink,
          surfaceTintColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFAFBF8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
      home: const AppGate(),
    );
  }
}

class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> with WidgetsBindingObserver {
  bool _splashFinished = false;
  bool _wasInBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasInBackground = true;
    } else if (state == AppLifecycleState.resumed && _wasInBackground) {
      _wasInBackground = false;
      setState(() => _splashFinished = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _splashFinished
          ? context.watch<RealEstateStore>().isSignedIn
                ? const RealEstateShell(key: ValueKey('real-estate-shell'))
                : const LoginPage(key: ValueKey('login-page'))
          : WelcomeSplash(
              key: const ValueKey('welcome-splash'),
              onFinished: () => setState(() => _splashFinished = true),
            ),
    );
  }
}

class RealEstateShell extends StatelessWidget {
  const RealEstateShell({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RealEstateStore>();
    final isWide = MediaQuery.sizeOf(context).width >= 850;
    final pages = store.isAdmin ? _adminPages : _customerPages;
    final currentIndex = store.selectedPage.clamp(0, pages.length - 1);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.asset(
                'assets/images/al_real_estate_logo.jpg',
                height: 40,
                width: 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A L Real Estate Service',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.forest,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Property services in Sylhet',
                    style: TextStyle(color: AppColors.muted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (isWide)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF4EFE4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  store.isAdmin ? 'ADMIN' : 'CUSTOMER',
                  style: const TextStyle(
                    color: AppColors.forest,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .5,
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Facebook page',
            onPressed: () => showBusinessContact(context),
            icon: const Icon(Icons.facebook_rounded),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account menu',
            onSelected: (value) {
              if (value == 'profile' && !store.isAdmin) {
                store.selectPage(5);
              } else if (value == 'logout') {
                store.signOut();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'profile', child: Text(store.customerName)),
              const PopupMenuItem(value: 'logout', child: Text('Log out')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: const Color(0xFFE7EFE6),
                child: Text(
                  store.isAdmin
                      ? 'A'
                      : store.customerName.isEmpty
                      ? 'C'
                      : store.customerName[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.forest,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            _DesktopNavigation(
              pages: pages,
              selectedIndex: currentIndex,
              onSelected: store.selectPage,
              isAdmin: store.isAdmin,
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: KeyedSubtree(
                key: ValueKey('${store.isAdmin}:$currentIndex'),
                child: pages[currentIndex].builder(context),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : _MobileNavigation(
              isAdmin: store.isAdmin,
              selectedPage: currentIndex,
              pages: pages,
              onSelect: store.selectPage,
            ),
    );
  }
}

class _PageInfo {
  const _PageInfo(this.label, this.icon, this.builder);
  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

final _customerPages = [
  _PageInfo('Home', Icons.home_outlined, (_) => const HomePage()),
  _PageInfo(
    'Properties',
    Icons.apartment_rounded,
    (_) => const PropertiesPage(),
  ),
  _PageInfo('Services', Icons.handyman_outlined, (_) => const ServicesPage()),
  _PageInfo(
    'Favourites',
    Icons.favorite_border_rounded,
    (_) => const FavoritesPage(),
  ),
  _PageInfo(
    'My requests',
    Icons.receipt_long_outlined,
    (_) => const RequestsPage(),
  ),
  _PageInfo(
    'My profile',
    Icons.person_outline_rounded,
    (_) => const CustomerProfilePage(),
  ),
];

final _adminPages = [
  _PageInfo(
    'Dashboard',
    Icons.dashboard_outlined,
    (_) => const AdminDashboard(),
  ),
  _PageInfo(
    'Listings',
    Icons.apartment_rounded,
    (_) => const ManageListingsPage(),
  ),
  _PageInfo(
    'Requests',
    Icons.inbox_outlined,
    (_) => const ManageRequestsPage(),
  ),
  _PageInfo('Customers', Icons.groups_outlined, (_) => const CustomersPage()),
];

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({
    required this.pages,
    required this.selectedIndex,
    required this.onSelected,
    required this.isAdmin,
  });

  final List<_PageInfo> pages;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 226,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 20, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14, bottom: 12),
            child: Text(
              'MENU',
              style: TextStyle(
                color: Colors.blueGrey.shade400,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          ...List.generate(pages.length, (index) {
            final item = pages[index];
            final selected = selectedIndex == index;
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onSelected(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFE9F1E9) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        size: 19,
                        color: selected
                            ? AppColors.green
                            : const Color(0xFF73817B),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        item.label,
                        style: TextStyle(
                          color: selected ? AppColors.forest : AppColors.ink,
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_city_outlined,
                  color: AppColors.green,
                  size: 20,
                ),
                SizedBox(height: 8),
                Text(
                  'A L Real Estate',
                  style: TextStyle(
                    color: AppColors.forest,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Sylhet, Bangladesh',
                  style: TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isAdmin ? 'Admin workspace' : 'Customer workspace',
            style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation({
    required this.isAdmin,
    required this.selectedPage,
    required this.pages,
    required this.onSelect,
  });

  final bool isAdmin;
  final int selectedPage;
  final List<_PageInfo> pages;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final visible = isAdmin ? [0, 1, 2] : [0, 1, 2];
    final active = visible.indexOf(selectedPage);
    return NavigationBar(
      selectedIndex: active < 0 ? 3 : active,
      onDestinationSelected: (index) {
        if (index < visible.length) {
          onSelect(visible[index]);
        } else {
          _showMorePages(context, pages, onSelect);
        }
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          label: isAdmin ? 'Dashboard' : 'Home',
        ),
        NavigationDestination(
          icon: Icon(isAdmin ? Icons.apartment_rounded : Icons.search_rounded),
          label: isAdmin ? 'Listings' : 'Properties',
        ),
        NavigationDestination(
          icon: Icon(isAdmin ? Icons.inbox_outlined : Icons.handyman_outlined),
          label: isAdmin ? 'Requests' : 'Services',
        ),
        const NavigationDestination(
          icon: Icon(Icons.menu_rounded),
          label: 'More',
        ),
      ],
    );
  }
}

Future<void> _showMorePages(
  BuildContext context,
  List<_PageInfo> pages,
  ValueChanged<int> onSelect,
) async {
  final selected = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 3; index < pages.length; index++)
            ListTile(
              leading: Icon(pages[index].icon),
              title: Text(pages[index].label),
              onTap: () => Navigator.pop(context, index),
            ),
        ],
      ),
    ),
  );
  if (selected != null) onSelect(selected);
}
