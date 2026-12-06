import 'package:flutter/material.dart';

import 'admin_pages.dart';
import 'auth.dart';
import 'customer_pages.dart';
import 'data.dart';
import 'seller_pages.dart';
import 'state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(Scope(state: state, child: const BoighorApp()));
}

ThemeData _buildTheme(Brightness b) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0B7A63),
    brightness: b,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        b == Brightness.light ? const Color(0xFFF2F7F5) : const Color(0xFF0A1311),
  );
}

class BoighorApp extends StatelessWidget {
  const BoighorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    return MaterialApp(
      title: 'বইঘর',
      debugShowCheckedModeBanner: false,
      themeMode: s.themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: const Root(),
    );
  }
}

/// Chooses the screen from who is logged in.
class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final u = s.me;
    if (u == null) return const AuthPage();
    if (u.role == 'admin') return const AdminShell();
    if (u.role == 'seller') {
      return u.status == 'active'
          ? const SellerShell()
          : const PendingSellerPage();
    }
    return const CustomerShell();
  }
}

Widget _badge(int n, Widget icon) =>
    Badge(isLabelVisible: n > 0, label: Text(bn(n)), child: icon);

// ---------------------------------------------------------------------
class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final count = s.totals.count;

    return Scaffold(
      body: IndexedStack(
        index: s.tab,
        children: const [
          HomePage(),
          WishPage(),
          CartPage(),
          OrdersPage(),
          AccountPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: s.tab,
        onDestinationSelected: s.goTab,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'হোম'),
          const NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'উইশলিস্ট'),
          NavigationDestination(
              icon: _badge(count, const Icon(Icons.shopping_cart_outlined)),
              selectedIcon: _badge(count, const Icon(Icons.shopping_cart)),
              label: 'কার্ট'),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'অর্ডার'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'আমার'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
class SellerShell extends StatelessWidget {
  const SellerShell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final fresh = s.newLinesOf(s.me!.id);

    return Scaffold(
      body: IndexedStack(
        index: s.tab,
        children: const [
          SellerDashboard(),
          SellerBooksPage(),
          SellerOrdersPage(),
          SellerProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: s.tab,
        onDestinationSelected: s.goTab,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'ড্যাশবোর্ড'),
          const NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'আমার বই'),
          NavigationDestination(
              icon: _badge(fresh, const Icon(Icons.inbox_outlined)),
              selectedIcon: _badge(fresh, const Icon(Icons.inbox)),
              label: 'অর্ডার'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'প্রোফাইল'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final pending = s.pendingSellers;

    return Scaffold(
      body: IndexedStack(
        index: s.tab,
        children: const [
          AdminDashboard(),
          AdminUsersPage(),
          AdminBooksPage(),
          AdminOrdersPage(),
          AdminMorePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: s.tab,
        onDestinationSelected: s.goTab,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'ড্যাশবোর্ড'),
          NavigationDestination(
              icon: _badge(pending, const Icon(Icons.people_outline)),
              selectedIcon: _badge(pending, const Icon(Icons.people)),
              label: 'ব্যবহারকারী'),
          const NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'বই'),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'অর্ডার'),
          const NavigationDestination(
              icon: Icon(Icons.more_horiz),
              selectedIcon: Icon(Icons.more_horiz),
              label: 'আরও'),
        ],
      ),
    );
  }
}
