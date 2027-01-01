import 'customer_food_card.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MezaffApp());
}

class Food {
  final String name;
  final String description;
  final int price;
  final IconData icon;
  final String id;
  final String imageUrl;
final String restaurantId;
final String ownerId;
  final String menuItemId;

  const Food(this.name, this.description, this.price, this.icon, {this.id = '', this.imageUrl = '', this.restaurantId = '', this.ownerId = '', this.menuItemId = ''});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Food &&
          (id.isNotEmpty && other.id.isNotEmpty
              ? id == other.id
              : name == other.name &&
                  description == other.description &&
                  price == other.price &&
                  icon == other.icon);

  @override
  int get hashCode => id.isNotEmpty
      ? id.hashCode
      : Object.hash(name, description, price, icon);
}

class MezaffApp extends StatelessWidget {
  const MezaffApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mezaff Eats',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF6B00)),
        useMaterial3: true,
      ),
      home: AuthGate(customerHomeBuilder: _customerHome),
    );
  }
}

Widget _customerHome(BuildContext context) => const HomePage();

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<Food, int> cart = {};

  final foods = const [
    Food('Classic Burger', 'Fresh and delicious burger', 149, Icons.lunch_dining),
    Food('Cheese Pizza', 'Loaded with extra cheese', 249, Icons.local_pizza),
    Food('French Fries', 'Crispy golden fries', 99, Icons.fastfood),
    Food('Chicken Biryani', 'Aromatic Kashmiri-style biryani', 199, Icons.rice_bowl),
  ];

  int get count => cart.values.fold(0, (a, b) => a + b);

  void add(Food food) {
    if (cart.isNotEmpty &&
        cart.keys.any((item) => item.restaurantId != food.restaurantId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart already has items from another restaurant. Please clear your cart first.'),
        ),
      );
      return;
    }

    setState(() {
      cart[food] = (cart[food] ?? 0) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF071A35)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.restaurant, color: Colors.white, size: 40),
                  SizedBox(height: 12),
                  Text('Mezaff Eats',
                      style: TextStyle(color: Colors.white, fontSize: 22)),
                  Text('Taste Happiness at Your Doorstep.',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            for (final item in [
              (Icons.receipt_long, 'Orders'),
              (Icons.favorite_border, 'Favourites'),
              (Icons.person_outline, 'Profile'),
            ])
              ListTile(
                leading: Icon(item.$1),
                title: Text(item.$2),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.$2} page is coming soon.')),
                  );
                },
              ),
          ],
        ),
      ),
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
        title: const Text('Mezaff Eats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () {
              final user = FirebaseAuth.instance.currentUser;
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('My Profile'),
                  content: Text(user?.email ?? 'No signed-in account found'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),


        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B00),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome to Mezaff Eats!',
                    style: TextStyle(color: Colors.white, fontSize: 23,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text('Taste Happiness at Your Doorstep.',
                    style: TextStyle(color: Colors.white, fontSize: 17)),
                SizedBox(height: 8),
                Text('Your favourite food is just a tap away!',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text('Popular Food',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...foods.map((food) => Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFFFE5D2),
                    child: Icon(food.icon, color: const Color(0xFFFF6B00)),
                  ),
                  title: Text(food.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${food.description}\n₹${food.price}'),
                  isThreeLine: true,
                  trailing: ElevatedButton(
                    onPressed: () => add(food),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B00),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Add'),
                  ),
                ),
              )),

          const SizedBox(height: 20),
          const Text(
            'Approved Restaurants',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('restaurants')
                .where('status', isEqualTo: 'approved')
                .snapshots(),
            builder: (context, restaurantSnapshot) {
              if (restaurantSnapshot.hasError) {
                return const Text('Unable to load restaurants.');
              }
              if (!restaurantSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final restaurants = restaurantSnapshot.data!.docs;
              if (restaurants.isEmpty) {
                return const Text('No approved restaurants yet.');
              }
              return Column(
                children: restaurants.map((restaurant) {
                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: restaurant.reference
                        .collection('menuItems')
                        .where('available', isEqualTo: true)
                        .snapshots(),
                    builder: (context, menuSnapshot) {
                      if (menuSnapshot.hasError) {
                        return const Text('Unable to load this menu.');
                      }
                      if (!menuSnapshot.hasData) {
                        return const LinearProgressIndicator();
                      }
                      final items = menuSnapshot.data!.docs;
                      if (items.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              restaurant.data()['restaurantName'] ?? 'Restaurant',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFF6B00),
                              ),
                            ),
                          ),
                          ...items.map((item) {
                            final data = item.data();
                            final food = Food(
                              data['name'] ?? 'Food item',
                              data['description'] ?? '',
                              ((data['price'] as num?) ?? 0).round(),
                              Icons.restaurant_menu,
        id: '${restaurant.id}_${item.id}',
          imageUrl: data['imageUrl'] ?? '',
restaurantId: restaurant.id,
ownerId: restaurant.data()['ownerId'] ?? '',
                  menuItemId: item.id,
                            );
                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 75,
                height: 75,
                child: food.imageUrl.isNotEmpty
                    ? Image.network(
                        food.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            const Icon(Icons.restaurant_menu),
                      )
                    : const Icon(Icons.restaurant_menu,
                        color: Color(0xFFFF6B00)),
              ),
            ),
            title: Text(food.name),
                                subtitle: Text(
                                  '${food.description}\n₹${food.price}',
                                ),
                                isThreeLine: true,
                                trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('favourites')
          .doc(food.id)
          .snapshots(),
      builder: (context, snapshot) {
        final isFavourite = snapshot.data?.exists ?? false;

        return IconButton(
          icon: Icon(
            isFavourite ? Icons.favorite : Icons.favorite_border,
            color: isFavourite ? Colors.red : Colors.grey,
          ),
          onPressed: () async {
            final user = FirebaseAuth.instance.currentUser;
            if (user == null) return;

            final ref = FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('favourites')
                .doc(food.id);

            try {
              final saved = await ref.get();

              if (saved.exists) {
                await ref.delete();
              } else {
                await ref.set({
                  'foodId': food.id,
                  'name': food.name,
                  'description': food.description,
                  'price': food.price,
                  'imageUrl': food.imageUrl,
                  'restaurantId': food.restaurantId,
                  'ownerId': food.ownerId,
                  'menuItemId': food.menuItemId,
                  'savedAt': FieldValue.serverTimestamp(),
                });
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Favourite error: $e')),
                );
              }
            }
          },
        );
      },
    ),
    ElevatedButton(
      onPressed: () => add(food),
      child: const Text('Add'),
    ),
  ],
),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xFFFFE0CC),
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CartPage(cart: cart)),
            );
          } else if (index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OrdersPage()),
        );
      } else if (index == 3) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FavouritesPage(onAdd: add),
    ),
  );
}
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Favourites'),
        ],
      ),
    );
  }
}


class FavouritesPage extends StatelessWidget {
  final void Function(Food) onAdd;

  const FavouritesPage({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Favourites')),
        body: const Center(child: Text('Please sign in first.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Favourites')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('favourites')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load favourites.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text('No favourites yet. Tap the heart on a food item!'),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final food = Food(
                data['name'] ?? 'Food item',
                data['description'] ?? '',
                ((data['price'] as num?) ?? 0).round(),
                Icons.restaurant_menu,
                id: data['foodId'] ?? doc.id,
                imageUrl: data['imageUrl'] ?? '',
                restaurantId: data['restaurantId'] ?? '',
                ownerId: data['ownerId'] ?? '',
                menuItemId: data['menuItemId'] ?? '',
              );

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: SizedBox(
                    width: 65,
                    height: 65,
                    child: food.imageUrl.isNotEmpty
                        ? Image.network(
                            food.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.restaurant_menu),
                          )
                        : const Icon(Icons.restaurant_menu),
                  ),
                  title: Text(food.name),
                  subtitle: Text('₹${food.price}'),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () async {
                          await doc.reference.delete();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_shopping_cart,
                            color: Color(0xFFFF6B00)),
                        onPressed: () => onAdd(food),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CartPage extends StatefulWidget {
  final Map<Food, int> cart;
  const CartPage({super.key, required this.cart});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int get total => widget.cart.entries.fold(
      0, (sum, item) => sum + item.key.price * item.value);

  void change(Food food, int amount) {
    setState(() {
      final quantity = (widget.cart[food] ?? 0) + amount;
      if (quantity <= 0) {
        widget.cart.remove(food);
      } else {
        widget.cart[food] = quantity;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
      ),
      body: widget.cart.isEmpty
          ? const Center(child: Text('Your cart is empty!'))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    children: widget.cart.keys.map((food) => ListTile(
                          title: Text(food.name),
                          subtitle: Text('₹${food.price} each'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => change(food, -1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${widget.cart[food]}'),
                              IconButton(
                                onPressed: () => change(food, 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        )).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('Total Amount: ₹$total',
                          style: const TextStyle(fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF6B00))),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => CheckoutPage(
        cart: widget.cart,
        total: total,
      ),
    ),
  );
},
                          child: const Text('Proceed to Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}



class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
      ),
      body: user == null
          ? const Center(child: Text('Please sign in to view orders.'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('customerId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load orders.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final orders = snapshot.data!.docs.toList()
                  ..sort((a, b) {
                    final at = a.data()['createdAt'] as Timestamp?;
                    final bt = b.data()['createdAt'] as Timestamp?;
                    return (bt?.millisecondsSinceEpoch ?? 0)
                        .compareTo(at?.millisecondsSinceEpoch ?? 0);
                  });
                if (orders.isEmpty) {
                  return const Center(child: Text('No orders yet.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index].data();
                    final items = (order['items'] as List?) ?? [];
                    final status = order['status'] ?? 'placed';
                    final time = order['createdAt'] as Timestamp?;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Order #${orders[index].id.substring(0, 6)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 17)),
                            if (time != null) Text('Date: ${time.toDate()}'),
                            const Divider(),
                            ...items.map((item) {
                              final food = Map<String, dynamic>.from(item as Map);
                              return Text(
                                  '${food['name']} × ${food['quantity']} — ₹${food['price']}');
                            }),
                            const Divider(),
                            Text('Total: ₹${order['total']}'),
                            Text('Payment: ${order['paymentMethod']}'),
                            const SizedBox(height: 8),
                            Text('Status: ${status.toString().toUpperCase()}',
                                style: const TextStyle(
                                    color: Color(0xFFFF6B00),
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  final Map<Food, int> cart;
  final int total;

  const CheckoutPage({
    super.key,
    required this.cart,
    required this.total,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String paymentMethod = 'Cash on Delivery';
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  
Future<void> placeOrder() async {
  if (nameController.text.trim().isEmpty ||
      phoneController.text.trim().length != 10 ||
      addressController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Enter your name, 10-digit phone and address.'),
      ),
    );
    return;
  }

  if (paymentMethod != 'Cash on Delivery') {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Online payment is not available yet. Please choose Cash on Delivery.'),
      ),
    );
    return;
  }

  if (_isPlacingOrder) return;

  final user = FirebaseAuth.instance.currentUser;
  final entries = widget.cart.entries.toList();

  if (user == null || entries.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please sign in and add food to your cart.')),
    );
    return;
  }

  final restaurantId = entries.first.key.restaurantId;
  final ownerId = entries.first.key.ownerId;

  if (restaurantId.isEmpty ||
      ownerId != restaurantId ||
      entries.any((e) =>
          e.key.restaurantId != restaurantId ||
          e.key.ownerId != ownerId ||
          e.key.menuItemId.isEmpty ||
          e.value <= 0)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invalid restaurant or cart items.')),
    );
    return;
  }

  setState(() => _isPlacingOrder = true);

  try {
    final restaurantRef = FirebaseFirestore.instance
        .collection('restaurants')
        .doc(restaurantId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final restaurant = await transaction.get(restaurantRef);

      if (!restaurant.exists ||
          restaurant.data()?['ownerId'] != ownerId ||
          restaurant.data()?['status'] != 'approved') {
        throw Exception('This restaurant is not available.');
      }

      final orderItems = <Map<String, dynamic>>[];
      double verifiedTotal = 0;

      for (final entry in entries) {
        final food = entry.key;
        final menuRef = restaurantRef
            .collection('menuItems')
            .doc(food.menuItemId);

        final menu = await transaction.get(menuRef);

        if (!menu.exists) {
          throw Exception('${food.name} is no longer available.');
        }

        final data = menu.data()!;
        if (data['available'] != true || data['price'] is! num) {
          throw Exception('${food.name} is out of stock.');
        }

        final price = (data['price'] as num).toDouble();

        if (price.round() != food.price) {
          throw Exception('Price changed for ${food.name}. Please refresh your cart.');
        }

        verifiedTotal += price * entry.value;

        orderItems.add({
          'menuItemId': food.menuItemId,
          'name': data['name'],
          'price': price,
          'quantity': entry.value,
        });
      }

      if (verifiedTotal.round() != widget.total) {
        throw Exception('Cart total changed. Please refresh your cart.');
      }

      final orderRef =
          FirebaseFirestore.instance.collection('orders').doc();

      transaction.set(orderRef, {
        'customerId': user.uid,
        'customerEmail': user.email ?? '',
        'customerName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'paymentMethod': 'Cash on Delivery',
        'total': verifiedTotal,
        'items': orderItems,
        'restaurantId': restaurantId,
        'ownerId': ownerId,
        'status': 'placed',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Order placed successfully!'),
        content: Text('Your order total is ₹${widget.total}. Payment: Cash on Delivery.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order failed: $e')),
      );
    }
  } finally {
    if (mounted) setState(() => _isPlacingOrder = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Delivery Details',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Customer name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: '10-digit phone number',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Full delivery address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Payment Method',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          RadioListTile<String>(
            title: const Text('Cash on Delivery'),
            value: 'Cash on Delivery',
            groupValue: paymentMethod,
            onChanged: (v) => setState(() => paymentMethod = v!),
          ),
          RadioListTile<String>(
            title: const Text('Google Pay / PhonePe / Other UPI'),
            value: 'UPI (Google Pay / PhonePe)',
            groupValue: paymentMethod,
            onChanged: (v) => setState(() => paymentMethod = v!),
          ),
          const SizedBox(height: 18),
          Text(
            'Total Amount: ₹${widget.total}',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF6B00),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: placeOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
