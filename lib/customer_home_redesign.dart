import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerHomeRedesign extends StatefulWidget {
  final void Function(String name, String description, int price,
      String imageUrl, String restaurantId, String ownerId,
      String menuItemId) onAdd;

  const CustomerHomeRedesign({super.key, required this.onAdd});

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

  bool matchesCategory(Map<String, dynamic> data) {
    if (category == 'All') return true;

    final actual = value(data, 'category').trim().toLowerCase();
    final selected = category.toLowerCase();

    if (actual.isEmpty) return false;
    return actual == selected ||
        actual.contains(selected) ||
        selected.contains(actual);
  }

  bool matchesSearch(
      Map<String, dynamic> food, Map<String, dynamic> restaurant) {
    final query = search.text.trim().toLowerCase();
    if (query.isEmpty) return true;

    return value(food, 'name').toLowerCase().contains(query) ||
        value(food, 'description').toLowerCase().contains(query) ||
        value(food, 'category').toLowerCase().contains(query) ||
        value(restaurant, 'restaurantName').toLowerCase().contains(query);
  }

  Widget restaurantCard(
      BuildContext context, DocumentSnapshot restaurant) {
    final data = restaurant.data() as Map<String, dynamic>;
    final name = value(data, 'restaurantName').isEmpty
        ? 'Restaurant'
        : value(data, 'restaurantName');
    final photo = value(data, 'photoUrl');

    if (search.text.trim().isNotEmpty &&
        !name.toLowerCase().contains(search.text.trim().toLowerCase())) {
      return const SizedBox.shrink();
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CustomerRestaurantMenu(
              restaurant: restaurant,
              onAdd: widget.onAdd,
            ),
          ),
        );
      },
      child: Container(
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
                        child: Icon(Icons.restaurant,
                            size: 40, color: orange),
                      ),
                    )
                  : Image.network(
                      photo,
                      height: 105,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        height: 105,
                        child: Center(child: Icon(Icons.restaurant)),
                      ),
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
            const Padding(
              padding: EdgeInsets.only(left: 10),
              child: Text(
                'View menu →',
                style: TextStyle(color: orange, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget foodCard(DocumentSnapshot item, DocumentSnapshot restaurant) {
    final data = item.data() as Map<String, dynamic>;
    final restaurantData =
        restaurant.data() as Map<String, dynamic>;

    final name = value(data, 'name');
    final description = value(data, 'description');
    final photo = value(data, 'imageUrl');
    final price = data['price'] is num
        ? (data['price'] as num).toInt()
        : int.tryParse('${data['price']}') ?? 0;
    final available = data['available'] != false;

    final restaurantName =
        value(restaurantData, 'restaurantName').isEmpty
            ? 'Restaurant'
            : value(restaurantData, 'restaurantName');

    if (!matchesSearch(data, restaurantData) ||
        !matchesCategory(data)) {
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
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('$restaurantName\n$description'),
          isThreeLine: true,
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '₹$price',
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
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (available)
                TextButton(
                  onPressed: () => widget.onAdd(
                    name,
                    description,
                    price,
                    photo,
                    restaurant.id,
                    value(restaurantData, 'ownerId'),
                    item.id,
                  ),
                  child: const Text('ADD'),
                ),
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
              hintText: 'Search food, category or restaurant...',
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
          const Text(
            'Explore Categories',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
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
                      color: selected ? Colors.white : Colors.black87,
                    ),
                    onSelected: (_) => setState(() => category = item),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Special Offers',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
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
                Text(
                  'Delicious deals are coming!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Discover tasty food from local restaurants.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Popular Restaurants',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 185,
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
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final restaurants = snapshot.data!.docs;
                if (restaurants.isEmpty) {
                  return const Text('No approved restaurants yet.');
                }

                return ListView(
                  scrollDirection: Axis.horizontal,
                  children: restaurants
                      .map((restaurant) =>
                          restaurantCard(context, restaurant))
                      .toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Explore Foods',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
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
                return const Center(
                  child: CircularProgressIndicator(),
                );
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
                      if (foodSnapshot.hasError) {
                        return const SizedBox.shrink();
                      }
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

class CustomerRestaurantMenu extends StatelessWidget {
  final DocumentSnapshot restaurant;
  final void Function(String name, String description, int price,
      String imageUrl, String restaurantId, String ownerId,
      String menuItemId) onAdd;

  const CustomerRestaurantMenu({
    super.key,
    required this.restaurant,
    required this.onAdd,
  });

  static const orange = Color(0xFFFF6B00);
  static const cream = Color(0xFFFFF8F2);

  String value(Map<String, dynamic> data, String key) =>
      (data[key] ?? '').toString();

  @override
  Widget build(BuildContext context) {
    final data = restaurant.data() as Map<String, dynamic>;
    final name = value(data, 'restaurantName').isEmpty
        ? 'Restaurant'
        : value(data, 'restaurantName');
    final photo = value(data, 'photoUrl');

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: Text(name),
        backgroundColor: orange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: photo.isEmpty
                ? Container(
                    height: 150,
                    color: Colors.orange.shade50,
                    child: const Icon(
                      Icons.restaurant,
                      size: 65,
                      color: orange,
                    ),
                  )
                : Image.network(
                    photo,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      height: 150,
                      child: Center(child: Icon(Icons.restaurant)),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value(data, 'description'),
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 22),
          const Text(
            'Restaurant Menu',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: restaurant.reference
                .collection('menuItems')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Unable to load this menu: ${snapshot.error}');
              }
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final items = snapshot.data!.docs;
              if (items.isEmpty) {
                return const Text(
                  'This restaurant has not added food yet.',
                );
              }

              return Column(
                children: items.map((item) {
                  final food = item.data() as Map<String, dynamic>;
                  final foodName = value(food, 'name');
                  final description = value(food, 'description');
                  final image = value(food, 'imageUrl');
                  final price = food['price'] is num
                      ? (food['price'] as num).toInt()
                      : int.tryParse('${food['price']}') ?? 0;
                  final available = food['available'] != false;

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
                        leading: image.isEmpty
                            ? const CircleAvatar(
                                backgroundColor: Color(0xFFFFE5D2),
                                child: Icon(Icons.fastfood, color: orange),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  image,
                                  width: 65,
                                  height: 65,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.fastfood),
                                ),
                              ),
                        title: Text(
                          foodName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(description),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '₹$price',
                              style: const TextStyle(
                                color: orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (available)
                              TextButton(
                                onPressed: () => onAdd(
                                  foodName,
                                  description,
                                  price,
                                  image,
                                  restaurant.id,
                                  value(data, 'ownerId'),
                                  item.id,
                                ),
                                child: const Text('ADD'),
                              )
                            else
                              const Text(
                                'SOLD OUT',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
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
