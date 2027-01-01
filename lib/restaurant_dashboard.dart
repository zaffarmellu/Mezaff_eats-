import 'menu_management.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RestaurantDashboard extends StatefulWidget {
  final Map<String, dynamic> restaurant;
  final String restaurantId;

  const RestaurantDashboard({super.key, required this.restaurant, required this.restaurantId});

  @override
  State<RestaurantDashboard> createState() => _RestaurantDashboardState();
}

class _RestaurantDashboardState extends State<RestaurantDashboard> {
  static const orange = Color(0xFFFF6B00);
  static const cream = Color(0xFFFFF8F2);
  static const navy = Color(0xFF17243A);

  int selectedTab = 0;
  String searchText = '';

  final user = FirebaseAuth.instance.currentUser!;

  Stream<QuerySnapshot<Map<String, dynamic>>> get ordersStream =>
      FirebaseFirestore.instance
          .collection('orders')
          .where('ownerId', isEqualTo: user.uid)
          .snapshots();

  Future<void> updateOrder(String id, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(id)
          .update({'status': status});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order $status successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update order: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        title: const Text(
          'Mezaff Eats',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (_) => ListTile(
                leading: const Icon(Icons.store),
                title: Text(widget.restaurant['restaurantName'] ?? 'My Restaurant'),
                subtitle: Text(user.email ?? ''),
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                FirebaseAuth.instance.signOut();
              } else if (value == 'menu') {
                Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MenuManagementPage(restaurantId: widget.restaurantId),
        ),
      );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'menu', child: Text('Manage Menu')),
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ordersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load orders: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final ad = a.data()['createdAt'] as Timestamp?;
              final bd = b.data()['createdAt'] as Timestamp?;
              return (bd?.millisecondsSinceEpoch ?? 0)
                  .compareTo(ad?.millisecondsSinceEpoch ?? 0);
            });

          final pending = orders.where((o) => o.data()['status'] == 'placed').length;
          final preparing = orders.where((o) => o.data()['status'] == 'preparing').length;
          final completed = orders.where((o) => o.data()['status'] == 'completed').length;
          final completedOrders =
              orders.where((o) => o.data()['status'] == 'completed');

          final gross = completedOrders.fold<double>(
            0,
            (sum, order) => sum + ((order.data()['total'] as num?)?.toDouble() ?? 0),
          );
          final commission = gross * 0.10;
          final net = gross * 0.90;

          final filtered = orders.where((order) {
            final data = order.data();
            final query = searchText.toLowerCase();
            return (data['customerName'] ?? '').toString().toLowerCase().contains(query) ||
                order.id.toLowerCase().contains(query);
          }).toList();

          return Column(
            children: [
              Expanded(
                child: selectedTab == 2
                    ? _deliveryPage()
                    : selectedTab == 1
                        ? _ordersPage(filtered.where((o) =>
                            o.data()['status'] == 'placed').toList())
                        : _dashboardPage(
                            orders,
                            filtered,
                            pending,
                            preparing,
                            completed,
                            gross,
                            commission,
                            net,
                          ),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => searchText = value),
                  decoration: InputDecoration(
                    hintText: 'Search orders or customers...',
                    prefixIcon: const Icon(Icons.search, color: orange),
                    filled: true,
                    fillColor: cream,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        onTap: (index) => setState(() => selectedTab = index),
        selectedItemColor: orange,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Overview',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'New Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.delivery_dining),
            label: 'Delivery Boy',
          ),
        ],
      ),
    );
  }

  Widget _dashboardPage(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> orders,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> filtered,
    int pending,
    int preparing,
    int completed,
    double gross,
    double commission,
    double net,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Welcome, ${widget.restaurant['restaurantName'] ?? 'Restaurant'}!',
          style: const TextStyle(
            color: navy,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        const Text('Here is your restaurant overview.',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 18),
        _sectionTitle('Revenue Statistics'),
        Row(
          children: [
            Expanded(
              child: _statCard(
                'Gross Sales',
                '₹${gross.toStringAsFixed(0)}',
                Icons.trending_up,
                Colors.green,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                'Your Earnings',
                '₹${net.toStringAsFixed(0)}',
                Icons.account_balance_wallet_outlined,
                orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _moneyRow('Gross completed sales', gross),
              _moneyRow('Mezaff commission (10%)', commission),
              const Divider(),
              _moneyRow('Restaurant net (90%)', net, bold: true),
              const SizedBox(height: 5),
              const Text(
                'Calculated from completed orders. This is not a payout confirmation.',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Orders Overview'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.8,
          children: [
            _smallStat('Total Orders', '${orders.length}', Icons.shopping_bag),
            _smallStat('New Orders', '$pending', Icons.notifications_active),
            _smallStat('Preparing', '$preparing', Icons.restaurant),
            _smallStat('Completed', '$completed', Icons.check_circle),
          ],
        ),
        const SizedBox(height: 20),
        _sectionTitle('Recent Orders'),
        if (filtered.isEmpty)
          _emptyMessage('No orders found yet.')
        else
          ...filtered.take(8).map(_orderCard),
      ],
    );
  }

  Widget _ordersPage(List<QueryDocumentSnapshot<Map<String, dynamic>>> orders) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('New Orders'),
        if (orders.isEmpty)
          _emptyMessage('No new orders right now.')
        else
          ...orders.map(_orderCard),
      ],
    );
  }

  Widget _deliveryPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.delivery_dining, size: 65, color: orange),
        const SizedBox(height: 12),
        const Text(
          'Delivery Boy',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: navy),
        ),
        const SizedBox(height: 10),
        const Text(
          'Delivery partner registration and order assignment will be added here.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _orderCard(QueryDocumentSnapshot<Map<String, dynamic>> order) {
    final data = order.data();
    final status = (data['status'] ?? 'placed').toString();
    final items = (data['items'] as List?) ?? [];

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${order.id.substring(0, order.id.length > 6 ? 6 : order.id.length)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Chip(label: Text(status.toUpperCase())),
              ],
            ),
            Text('Customer: ${data['customerName'] ?? 'Customer'}'),
            Text('Phone: ${data['phone'] ?? ''}'),
            Text('Address: ${data['address'] ?? ''}'),
            const SizedBox(height: 8),
            ...items.map((item) => Text(
              '${item['name'] ?? 'Item'} × ${item['quantity'] ?? 1}',
            )),
            const Divider(),
            Text(
              'Total: ₹${data['total'] ?? 0}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text('Payment: ${data['paymentMethod'] ?? 'Cash on Delivery'}'),
            const SizedBox(height: 8),
            if (status == 'placed')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      onPressed: () => updateOrder(order.id, 'accepted'),
                      child: const Text('Accept', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => updateOrder(order.id, 'rejected'),
                      child: const Text('Reject'),
                    ),
                  ),
                ],
              ),
            if (status == 'accepted')
              _statusButton(order.id, 'preparing'),
            if (status == 'preparing')
              _statusButton(order.id, 'ready'),
            if (status == 'ready')
              _statusButton(order.id, 'completed'),
          ],
        ),
      ),
    );
  }

  Widget _statusButton(String id, String next) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: orange),
        onPressed: () => updateOrder(id, next),
        child: Text('Mark $next', style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            child: Text(value, style: const TextStyle(
              fontSize: 21, fontWeight: FontWeight.bold, color: navy,
            )),
          ),
        ],
      ),
    );
  }

  Widget _smallStat(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: orange, size: 25),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: navy,
                )),
                Text(title, style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(title, style: const TextStyle(
      fontSize: 18, fontWeight: FontWeight.bold, color: navy,
    )),
  );

  Widget _moneyRow(String title, double amount, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        )),
        Text('₹${amount.toStringAsFixed(0)}', style: TextStyle(
          fontWeight: FontWeight.bold,
          color: bold ? Colors.green : navy,
        )),
      ],
    ),
  );

  Widget _emptyMessage(String message) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(child: Text(message)),
  );
}
