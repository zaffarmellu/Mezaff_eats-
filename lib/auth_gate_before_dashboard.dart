import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_management.dart';
import 'admin_dashboard.dart';

class AuthGate extends StatelessWidget {
  final WidgetBuilder customerHomeBuilder;

  const AuthGate({super.key, required this.customerHomeBuilder});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, auth) {
        if (auth.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = auth.data;
        if (user == null) return const AuthPage();

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
          builder: (context, profile) {
            if (profile.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            if (FirebaseAuth.instance.currentUser?.uid ==
    '3HQy28RgSgYYcbnCeLVXa1BEn8z1') {
  return const AdminDashboard();
}

if (!profile.hasData || !profile.data!.exists) {
              return const AuthPage();
            }

            final data = profile.data!.data() as Map<String, dynamic>;
            if (data['role'] == 'restaurant') {
              return const RestaurantDashboard();
            }
            return customerHomeBuilder(context);
          },
        );
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool registering = false;
  bool loading = false;
  String role = 'customer';

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty ||
        (registering && (name.text.trim().isEmpty || phone.text.trim().isEmpty))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields.')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      UserCredential result;

      if (registering) {
        result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );

        await FirebaseFirestore.instance.collection('users').doc(result.user!.uid).set({
          'name': name.text.trim(),
          'phone': phone.text.trim(),
          'email': email.text.trim(),
          'role': role,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Authentication failed.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not complete registration: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF6B00);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.restaurant, size: 65, color: orange),
                const SizedBox(height: 12),
                const Text('Mezaff Eats',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                const Text('Taste Happiness at Your Doorstep.',
                  textAlign: TextAlign.center),
                const SizedBox(height: 28),
                Text(registering ? 'Create your account' : 'Welcome back',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                if (registering) ...[
                  TextField(controller: name, decoration: const InputDecoration(
                    labelText: 'Full name', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: phone, keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: role,
                    decoration: const InputDecoration(
                      labelText: 'Account type', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'customer', child: Text('Customer')),
                      DropdownMenuItem(value: 'restaurant', child: Text('Restaurant Owner')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => role = value);
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(controller: email, keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email address', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: password, obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password', border: OutlineInputBorder())),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange, foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15)),
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(registering ? 'Register' : 'Login'),
                ),
                TextButton(
                  onPressed: loading ? null : () => setState(() => registering = !registering),
                  child: Text(registering
                      ? 'Already have an account? Login'
                      : 'New here? Create an account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class RestaurantDashboard extends StatefulWidget {
  const RestaurantDashboard({super.key});

  @override
  State<RestaurantDashboard> createState() => _RestaurantDashboardState();
}

class _RestaurantDashboardState extends State<RestaurantDashboard> {
  final restaurantName = TextEditingController();
  final address = TextEditingController();
  final phone = TextEditingController();
  final cuisine = TextEditingController();
  final photoUrl = TextEditingController();
  bool loading = false;

  Future<void> registerRestaurant() async {
    if (restaurantName.text.trim().isEmpty ||
        address.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        cuisine.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields.')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final ref = FirebaseFirestore.instance
          .collection('restaurants')
          .doc(user.uid);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final existing = await transaction.get(ref);
        if (existing.exists) {
          throw Exception('You have already registered a restaurant.');
        }

        transaction.set(ref, {
          'ownerId': user.uid,
          'ownerEmail': user.email,
          'restaurantName': restaurantName.text.trim(),
          'address': address.text.trim(),
          'phone': phone.text.trim(),
          'cuisine': cuisine.text.trim(),
          'photoUrl': photoUrl.text.trim(),
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Restaurant registered successfully!')),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    restaurantName.dispose();
    address.dispose();
    phone.dispose();
    cuisine.dispose();
photoUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final ref = FirebaseFirestore.instance
        .collection('restaurants')
        .doc(user.uid);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Owner'),
        backgroundColor: const Color(0xFFFF6B00),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: ref.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.store, size: 65, color: Color(0xFFFF6B00)),
                    const SizedBox(height: 16),
                    Text(
                      data['restaurantName'] ?? 'Your Restaurant',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Address: ${data['address'] ?? ''}'),
                    Text('Phone: ${data['phone'] ?? ''}'),
                    Text('Cuisine: ${data['cuisine'] ?? ''}'),
                    const SizedBox(height: 12),
                    Text('Status: ${data['status'] ?? 'pending'}'),
                    const SizedBox(height: 16),
                    const Text('Restaurant registration complete.'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.restaurant_menu),
                label: const Text('Manage Menu'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MenuManagementPage(),
                    ),
                  );
                },
              ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.restaurant, size: 60, color: Color(0xFFFF6B00)),
                const SizedBox(height: 12),
                const Text(
                  'Register Your Restaurant',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: restaurantName,
                  decoration: const InputDecoration(
                    labelText: 'Restaurant name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: address,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Full restaurant address',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Restaurant phone number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cuisine,
                  decoration: const InputDecoration(
                    labelText: 'Cuisine type (e.g. Kashmiri, Indian)',
                    border: OutlineInputBorder(),
                  ),
                ),
                TextField(
  controller: photoUrl,
  decoration: const InputDecoration(
    labelText: 'Restaurant photo URL (optional)',
    hintText: 'Paste your restaurant image link',
    border: OutlineInputBorder(),
  ),
),
const SizedBox(height: 12),
const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: loading ? null : registerRestaurant,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Register Restaurant'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
