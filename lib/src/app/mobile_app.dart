import 'package:flutter/material.dart';

import '../core/app_assets.dart';
import '../core/api_client.dart';
import '../core/app_theme.dart';
import '../core/session_storage.dart';
import '../features/barber_detail_screen.dart';
import '../features/contact_screen.dart';
import '../features/home_screen.dart';
import '../features/login_screen.dart';
import '../features/my_bookings_screen.dart';
import 'app_controller.dart';

class MobileApp extends StatefulWidget {
  const MobileApp({super.key});

  @override
  State<MobileApp> createState() => _MobileAppState();
}

class _MobileAppState extends State<MobileApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController(
      apiClient: ApiClient(),
      sessionStorage: const SessionStorage(),
    )..bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Barber Booking',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: _controller.isBootstrapping
              ? const _SplashScreen()
              : _controller.isAuthenticated
                  ? _MobileShell(controller: _controller)
                  : LoginScreen(controller: _controller),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _MobileShell extends StatefulWidget {
  const _MobileShell({required this.controller});

  final AppController controller;

  @override
  State<_MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends State<_MobileShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        controller: widget.controller,
        onOpenBarber: (barber) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BarberDetailScreen(
                controller: widget.controller,
                barber: barber,
                onOpenMyBookings: () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                },
              ),
            ),
          );
        },
      ),
      MyBookingsScreen(controller: widget.controller),
      ContactScreen(controller: widget.controller),
    ];

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              AppAssets.logo,
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(widget.controller.salonContact?.displayName ?? 'Barber Booking'),
        actions: [
          IconButton(
            onPressed: widget.controller.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(child: pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) {
          setState(() {
            _selectedIndex = value;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.content_cut_rounded),
            label: 'Barberi',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'My bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_rounded),
            label: 'Contact',
          ),
        ],
      ),
    );
  }
}
