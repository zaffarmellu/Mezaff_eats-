import 'package:flutter/material.dart';

class FoodPhoto extends StatelessWidget {
  final String imageUrl;
  final double height;

  const FoodPhoto({
    super.key,
    required this.imageUrl,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        imageUrl,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: height,
          color: const Color(0xFFFFE5D2),
          child: const Icon(
            Icons.restaurant,
            size: 45,
            color: Color(0xFFFF6B00),
          ),
        ),
      ),
    );
  }
}
