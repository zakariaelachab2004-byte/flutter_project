import 'package:flutter/material.dart';

import 'catalog_screen.dart';
import '../services/auth_service.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import '../theme/app_theme.dart';
import '../services/cart_service.dart';
import '../models/cart_item.dart';
import '../widgets/raja_verde_logo.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final CartService _cartService = CartService();

  final List<Widget> _pages = const [
    CatalogScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  void _selectIndex(int index) {
    if (_selectedIndex != index) setState(() => _selectedIndex = index);
  }

  Widget _brand() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/raja_logo.png',
          height: 38,
          errorBuilder: (_, __, ___) => const Icon(Icons.shield),
        ),
        const SizedBox(width: 10),
        const RajaVerdeLogo(fontSize: 20, compact: true),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        if (isDesktop) {
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 72,
              title: _brand(),
              actions: [
                _DesktopNavItem(
                  label: 'Acheter',
                  icon: Icons.storefront,
                  selected: _selectedIndex == 0,
                  onTap: () => _selectIndex(0),
                ),
                _CartDesktopItem(
                  stream: _cartService.getCartItems(),
                  selected: _selectedIndex == 1,
                  onTap: () => _selectIndex(1),
                ),
                _DesktopNavItem(
                  label: 'Profil',
                  icon: Icons.person_outline,
                  selected: _selectedIndex == 2,
                  onTap: () => _selectIndex(2),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => AuthService().logout(),
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Quitter'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                ),
                const SizedBox(width: 16),
              ],
            ),
            body: IndexedStack(index: _selectedIndex, children: _pages),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: _brand(),
            actions: [
              IconButton(
                tooltip: 'Se deconnecter',
                icon: const Icon(Icons.logout),
                onPressed: () => AuthService().logout(),
              ),
            ],
          ),
          body: IndexedStack(index: _selectedIndex, children: _pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectIndex,
            backgroundColor: AppTheme.surface,
            indicatorColor: AppTheme.primary.withValues(alpha: 0.35),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(Icons.shopping_bag),
                label: 'Acheter',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                selectedIcon: Icon(Icons.shopping_cart),
                label: 'Panier',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _DesktopNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: selected
              ? AppTheme.luminousGreen
              : AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _CartDesktopItem extends StatelessWidget {
  final Stream<List<CartItem>> stream;
  final bool selected;
  final VoidCallback onTap;

  const _CartDesktopItem({
    required this.stream,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CartItem>>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data?.length ?? 0;
        return TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: selected
                ? AppTheme.luminousGreen
                : AppTheme.textSecondary,
          ),
          child: Row(
            children: [
              Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                backgroundColor: AppTheme.emerald,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              const SizedBox(width: 8),
              const Text('Panier'),
            ],
          ),
        );
      },
    );
  }
}
