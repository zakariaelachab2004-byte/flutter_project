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
  late final Stream<List<CartItem>> _cartStream;

  final List<Widget> _pages = const [
    CatalogScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _cartStream = _cartService.getCartItems();
  }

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

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: isDesktop ? 72 : null,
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
          bottomNavigationBar: StreamBuilder<List<CartItem>>(
            stream: _cartStream,
            builder: (context, snapshot) {
              final itemCount = snapshot.data?.length ?? 0;
              return BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _selectIndex,
                backgroundColor: AppTheme.surface,
                selectedItemColor: AppTheme.luminousGreen,
                unselectedItemColor: AppTheme.textSecondary,
                items: [
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.shopping_bag_outlined),
                    activeIcon: Icon(Icons.shopping_bag),
                    label: 'Acheter',
                  ),
                  BottomNavigationBarItem(
                    icon: Badge(
                      isLabelVisible: itemCount > 0,
                      label: Text('$itemCount'),
                      backgroundColor: AppTheme.emerald,
                      child: const Icon(Icons.shopping_cart_outlined),
                    ),
                    activeIcon: Badge(
                      isLabelVisible: itemCount > 0,
                      label: Text('$itemCount'),
                      backgroundColor: AppTheme.emerald,
                      child: const Icon(Icons.shopping_cart),
                    ),
                    label: 'Panier',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    activeIcon: Icon(Icons.person),
                    label: 'Profil',
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
