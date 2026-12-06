import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
import '../widgets/clothing_image.dart';
import '../widgets/eagle_background.dart';
import '../widgets/raja_verde_logo.dart';

class DetailScreen extends StatefulWidget {
  final Clothing clothing;

  const DetailScreen({super.key, required this.clothing});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final CartService _cartService = CartService();

  bool _isLoading = false;

  Future<void> _addToCart() async {
    setState(() => _isLoading = true);

    try {
      await _cartService.addToCart(widget.clothing);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vêtement ajouté au panier !'),
          backgroundColor: AppTheme.primary,
        ),
      );
    } catch (e) {
      debugPrint('Erreur panier : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ajouter le vêtement.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildInfo(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clothing = widget.clothing;

    return Scaffold(
      appBar: AppBar(
        title: const RajaVerdeLogo(fontSize: 18, compact: true),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Retour'),
          ),
        ],
      ),
      body: EagleBackground(
        compact: true,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 800;
                final image = Container(
                  height: isDesktop ? 620 : 380,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.paper,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Hero(
                    tag: 'clothing-${clothing.id}',
                    child: ClothingImage(
                      imageUrl: clothing.imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'COLLECTION RAJA VERDE',
                      style: TextStyle(
                        color: AppTheme.luminousGreen,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      clothing.title,
                      style: TextStyle(
                        fontSize: isDesktop ? 42 : 32,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${clothing.price.toStringAsFixed(0)} DH',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.luminousGreen,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInfo('Catégorie', clothing.category),
                    const SizedBox(height: 10),
                    _buildInfo('Taille', clothing.size),
                    const SizedBox(height: 10),
                    _buildInfo('Marque', clothing.brand),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _addToCart,
                        icon: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.shopping_cart_outlined),
                        label: Text(
                          _isLoading
                              ? 'Ajout en cours...'
                              : 'Ajouter au panier',
                        ),
                      ),
                    ),
                  ],
                );

                return SingleChildScrollView(
                  padding: EdgeInsets.all(isDesktop ? 32 : 16),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: image),
                            const SizedBox(width: 32),
                            Expanded(flex: 5, child: details),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            image,
                            const SizedBox(height: 24),
                            details,
                          ],
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
