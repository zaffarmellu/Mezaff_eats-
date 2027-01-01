import 'package:flutter/material.dart';

class CustomerFoodCard extends StatelessWidget {
  final String name;
  final String restaurantName;
  final String imageUrl;
  final double price;
  final bool available;
  final VoidCallback? onAdd;
  final VoidCallback? onTap;

  const CustomerFoodCard({
    super.key,
    required this.name,
    required this.restaurantName,
    required this.imageUrl,
    required this.price,
    required this.available,
    this.onAdd,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF6B00);

    return Opacity(
      opacity: available ? 1 : 0.55,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          onTap: onTap,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: imageUrl.isEmpty
                ? const SizedBox(
                    width: 65,
                    height: 65,
                    child: Icon(Icons.fastfood),
                  )
                : Image.network(
                    imageUrl,
                    width: 65,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.fastfood),
                  ),
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(restaurantName),
              Text(
                '₹${price.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (!available)
                const Text(
                  'SOLD OUT',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          trailing: available
              ? ElevatedButton(
                  onPressed: onAdd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Add'),
                )
              : const Text(
                  'Unavailable',
                  style: TextStyle(color: Colors.red),
                ),
        ),
      ),
    );
  }
}
