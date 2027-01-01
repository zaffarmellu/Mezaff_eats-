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

  const Food(this.name, this.description, this.price, this.icon, {this.id = '', this.imageUrl = ''});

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
    setState(() => cart[food] = (cart[food] ?? 0) + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
        title: const Text('Mezaff Eats'),
        actions: [
          IconButton(
            icon: Badge(
              label: Text('$count'),
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartPage(cart: cart),
                ),
              );
              setState(() {});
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
                                trailing: ElevatedButton(
                                  onPressed: () => add(food),
                                  child: const Text('Add'),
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

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void placeOrder() {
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

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Checkout demo'),
        content: Text(
          'Details entered successfully.\\n'
          'Payment: $paymentMethod\\n'
          'Total: ₹${widget.total}\\n\\n'
          'Real order placement and payment verification '
          'will be enabled after backend and payment setup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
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
