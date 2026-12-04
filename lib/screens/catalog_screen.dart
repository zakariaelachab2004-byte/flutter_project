import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/clothing_card.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  Widget buildBanner(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppTheme.darkGreen,
              child: const Center(
                child: Text(
                  'RAJA STORE',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Clothing>>(
      stream: FirestoreService().getClothes(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Erreur de chargement des produits'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final clothes = snapshot.data!;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildBanner('assets/images/raja_banner.jpg'),
                        const SizedBox(height: 24),
                        const Text(
                          'Nouvelle collection 2026/2027',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 12),
                        buildBanner('assets/images/raja_collection.jpg'),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            const Text(
                              'Nos produits',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkGreen,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${clothes.length} articles',
                              style: const TextStyle(color: AppTheme.primary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                if (clothes.isEmpty)
                  const SliverToBoxAdapter(
                    child: Center(child: Text('Aucun vêtement disponible')),
                  ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return ClothingCard(
                        clothing: clothes[index],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DetailScreen(clothing: clothes[index]),
                            ),
                          );
                        },
                      );
                    }, childCount: clothes.length),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
