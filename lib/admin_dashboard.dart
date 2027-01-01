import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Future<void> _changeStatus(
    BuildContext context,
    String ownerId,
    String status,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(ownerId)
          .update({'status': status});

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restaurant $status successfully')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mezaff Eats Admin'),
        backgroundColor: const Color(0xFFFF6B00),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('restaurants')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final restaurants = snapshot.data!.docs;

          final pending = restaurants
              .where((r) => r.data()['status'] == 'pending')
              .toList();

          final approved = restaurants
              .where((r) => r.data()['status'] == 'approved')
              .toList();

          final rejected = restaurants
              .where((r) => r.data()['status'] == 'rejected')
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Restaurant Applications',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              _section(
                context,
                'Pending Applications',
                pending,
                showActions: true,
              ),
              _section(context, 'Approved Restaurants', approved),
              _section(context, 'Rejected Applications', rejected),
            ],
          );
        },
      ),
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> restaurants, {
    bool showActions = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$title (${restaurants.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            if (restaurants.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No restaurants here yet.'),
              ),
            ...restaurants.map((restaurant) {
              final data = restaurant.data();

              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  data['restaurantName']?.toString() ?? 'Unnamed restaurant',
                ),
                subtitle: Text(
                  'Owner: ${data['ownerEmail'] ?? 'N/A'}\n'
                  'Phone: ${data['phone'] ?? 'N/A'}\n'
                  'Address: ${data['address'] ?? 'N/A'}\n'
                  'Cuisine: ${data['cuisine'] ?? 'N/A'}',
                ),
                isThreeLine: true,
                trailing: showActions
                    ? PopupMenuButton<String>(
                        onSelected: (status) => _changeStatus(
                          context,
                          restaurant.id,
                          status,
                        ),
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'approved',
                            child: Text('Approve'),
                          ),
                          PopupMenuItem(
                            value: 'rejected',
                            child: Text('Reject'),
                          ),
                        ],
                      )
                    : null,
              );
            }),
          ],
        ),
      ),
    );
  }
}
