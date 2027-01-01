import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MenuManagementPage extends StatefulWidget {
  final String restaurantId;
  const MenuManagementPage({super.key, required this.restaurantId});

  @override
  State<MenuManagementPage> createState() => _MenuManagementPageState();
}

class _MenuManagementPageState extends State<MenuManagementPage> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
final imageUrlController = TextEditingController();
  final categoryController = TextEditingController();

  CollectionReference<Map<String, dynamic>> get menuRef {
    final id = widget.restaurantId;
    return FirebaseFirestore.instance
        .collection('restaurants')
        .doc(id)
        .collection('menuItems');
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    categoryController.dispose();
imageUrlController.dispose();
    super.dispose();
  }

  Future<void> showItemForm({DocumentSnapshot? item}) async {
    nameController.text = item?.get('name') ?? '';
    descriptionController.text = item?.get('description') ?? '';
    priceController.text = item == null ? '' : item.get('price').toString();
    categoryController.text = item?.get('category') ?? '';
imageUrlController.text = item?.get('imageUrl') ?? '';

    bool available = item == null
        ? true
        : (item.data() as Map<String, dynamic>)['available'] ?? true;

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(item == null ? 'Add Food Item' : 'Edit Food Item'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Food name'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter food name' : null,
                  ),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  TextFormField(
                    controller: priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Price in ₹'),
                    validator: (v) {
                      if (v == null || double.tryParse(v.trim()) == null) {
                        return 'Enter a valid price';
                      }
                      if (double.parse(v.trim()) <= 0) return 'Price must be above zero';
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category (e.g. Biryani, Wazwan)',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter category' : null,
                  ),
                  TextFormField(
  controller: imageUrlController,
  decoration: const InputDecoration(
    labelText: 'Food photo URL (optional)',
    hintText: 'Paste a direct food image link',
  ),
),
SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available'),
                    value: available,
                    onChanged: (v) => setDialogState(() => available = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final data = {
                  'name': nameController.text.trim(),
                  'description': descriptionController.text.trim(),
                  'price': double.parse(priceController.text.trim()),
                  'category': categoryController.text.trim(),
'imageUrl': imageUrlController.text.trim(),
                  'available': available,
                  'updatedAt': FieldValue.serverTimestamp(),
                };

                try {
                  if (item == null) {
                    await menuRef.add({
                      ...data,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  } else {
                    await menuRef.doc(item.id).update(data);
                  }

                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(item == null
                            ? 'Food item added!'
                            : 'Food item updated!'),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('Could not save item: $e')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> deleteItem(String id) async {
    try {
      await menuRef.doc(id).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Food item deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete item: $e')),
        );
      }
    }
  }

  Future<void> toggleAvailability(DocumentSnapshot item, bool value) async {
    try {
      await menuRef.doc(item.id).update({'available': value});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update availability: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Management'),
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
        onPressed: () => showItemForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Food'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: menuRef.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Menu error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!.docs;
          if (items.isEmpty) {
            return const Center(
              child: Text('No food items yet.\nTap Add Food to create your menu.',
                  textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final data = item.data();
              final available = data['available'] ?? true;

              return Card(
                child: ListTile(
                  title: Text(data['name'] ?? 'Food item'),
                  subtitle: Text(
                    '₹${data['price']} • ${data['category'] ?? ''}\n'
                    '${data['description'] ?? ''}\n'
                    '${available ? 'Available' : 'Out of Stock'}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (choice) {
                      if (choice == 'edit') showItemForm(item: item);
                      if (choice == 'delete') deleteItem(item.id);
                      if (choice == 'toggle') {
                        toggleAvailability(item, !available);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'toggle', child: Text('Toggle availability')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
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
