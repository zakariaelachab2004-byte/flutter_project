import 'dart:convert';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ClothingImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;

  const ClothingImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.contain,
  });

  Widget _placeholder() {
    return const Center(
      child: Icon(Icons.checkroom, size: 60, color: AppTheme.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl.startsWith('data:image/')) {
      try {
        final bytes = base64Decode(imageUrl.split(',').last);

        return Image.memory(
          bytes,
          fit: fit,
          errorBuilder: (_, __, ___) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    if (imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return Image.asset(
      imageUrl,
      fit: fit,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }
}
