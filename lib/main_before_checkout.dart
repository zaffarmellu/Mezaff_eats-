import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MezaffApp());
}

class Food {
  final String name;
  final String description;
  final int price;
  final IconData icon;

  const Food(this.name, this.description, this.price, this.icon);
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
      home: const HomePage(),
    );
  }
}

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
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Checkout coming next!'),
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
