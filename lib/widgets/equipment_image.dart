import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/equipment_model.dart';

class EquipmentImage extends StatelessWidget {
  final Equipment equipment;

  const EquipmentImage({super.key, required this.equipment});

  @override
  Widget build(BuildContext context) {
    final assetPath = equipment.imageAssetPath;
    if (assetPath != null) {
      return Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }

    final imageUrl = equipment.imageUrl;
    if (imageUrl.isEmpty) return _placeholder();
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.contain,
      placeholder: (context, url) => Container(
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (context, url, error) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.terrain, size: 48, color: Colors.grey),
      ),
    );
  }
}
