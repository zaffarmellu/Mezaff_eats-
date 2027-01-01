import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerHomeRedesign extends StatefulWidget {
  const CustomerHomeRedesign({super.key});

  @override
  State<CustomerHomeRedesign> createState() => _CustomerHomeRedesignState();
}

class _CustomerHomeRedesignState extends State<CustomerHomeRedesign> {
  final TextEditingController search = TextEditingController();
  String category = 'All';

  static const orange = Color(0xFFFF6B00);
  static const cream = Color(0xFFFFF8F2);

  final categories = [
    'All', 'Biryani', 'Pizza', 'Burgers', 'Chinese',
    'Kashmiri Food', 'Fast Food', 'Beverages', 'Desserts'
  ];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  String value(Map<String, dynamic> data, String key) =>
      (data[key] ?? '').toString();

  Widget restaurantCard(DocumentSnapshot restaurant) {
    final data = restaurant.data() as Map<String, dynamic>;
    final name = value(data, 'restaurantName').isEmpty
        ? 'Restaurant'
        : value(data, 'restaurantName');
    final photo = value(data, 'photoUrl');

    return Container(
      width: 175,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            child: photo.isEmpty
                ? Container(
                    height: 105,
                    color: Colors.orange.shade50,
                    child: const Center(
                      child: Icon(Icons.restaurant, size: 40, color: orange),
                    ),
                  )
                : Image.network(
                    photo,
                    height: 105,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const SizedBox(height: 105, child: Icon(Icons.restaurant)),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget foodCard(DocumentSnapshot item, DocumentSnapshot restaurant) {
    final data = item.data() as Map<String, dynamic>;
    final name = value(data, 'name');
    final description = value(data, 'description');
    final photo = value(data, 'imageUrl');
    final price = data['price'] ?? 0;
    final available = data['available'] != false;
    final restaurantData = restaurant.data() as Map<String, dynamic>;
    final restaurantName =
        value(restaurantData, 'restaurantName').isEmpty
            ? 'Restaurant'
            : value(restaurantData, 'restaurantName');

    final query = search.text.trim().toLowerCase();
    if (query.isNotEmpty &&
        !name.toLowerCase().contains(query) &&
        !restaurantName.toLowerCase().contains(query)) {
      return const SizedBox.shrink();
    }

    if (category != 'All' &&
        !name.toLowerCase().contains(category.toLowerCase()) &&
        !description.toLowerCase().contains(category.toLowerCase())) {
      return const SizedBox.shrink();
    }

    return Opacity(
      opacity: available ? 1 : 0.55,
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(10),
          leading: photo.isEmpty
              ? const CircleAvatar(
                  backgroundColor: Color(0xFFFFE5D2),
                  child: Icon(Icons.fastfood, color: orange),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    photo,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.fastfood, size: 45),
                  ),
                ),
          title: Text(name,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('$restaurantName\n$description'),
          isThreeLine: true,
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('₹$price',
                  style: const TextStyle(
                      color: orange, fontWeight: FontWeight.bold)),
              if (!available)
                const Text('SOLD OUT',
                    style: TextStyle(
                        color: Colors.red,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: cream,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search food or restaurant...',
              prefixIcon: const Icon(Icons.search, color: orange),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Explore Categories',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((item) {
                final selected = category == item;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(item),
                    selected: selected,
                    selectedColor: orange,
                    labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black87),
                    onSelected: (_) => setState(() => category = item),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 22),
          const Text('Special Offers',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: orange,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Delicious deals are coming!',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                Text('Discover tasty food from local restaurants.',
                    style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('Popular Restaurants',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 165,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('restaurants')
                  .where('status', isEqualTo: 'approved')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Unable to load restaurants.');
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final restaurants = snapshot.data!.docs;
                if (restaurants.isEmpty) {
                  return const Text('No approved restaurants yet.');
                }
                return ListView(
                  scrollDirection: Axis.horizontal,
                  children: restaurants.map(restaurantCard).toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          const Text('Explore Food',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('restaurants')
                .where('status', isEqualTo: 'approved')
                .snapshots(),
            builder: (context, restaurantSnapshot) {
              if (restaurantSnapshot.hasError) {
                return const Text('Unable to load food.');
              }
              if (!restaurantSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final restaurants = restaurantSnapshot.data!.docs;
              if (restaurants.isEmpty) {
                return const Text('No restaurants available.');
              }
              return Column(
                children: restaurants.map((restaurant) {
                  return StreamBuilder<QuerySnapshot>(
                    stream: restaurant.reference
                        .collection('menuItems')
                        .snapshots(),
                    builder: (context, foodSnapshot) {
                      if (!foodSnapshot.hasData) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        children: foodSnapshot.data!.docs
                            .map((food) => foodCard(food, restaurant))
                            .toList(),
                      );
                    },
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
