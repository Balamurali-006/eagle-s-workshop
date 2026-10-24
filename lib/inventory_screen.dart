import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final CollectionReference inventoryCollection =
      FirebaseFirestore.instance.collection('inventory');
  
  static const String adminPassword = 'psmohan726';
  
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'name'; // name, quantity, price
  bool _showLowStock = false;
  
  final List<String> _categories = [
    'All',
    'Engine Parts',
    'Brake System',
    'Suspension',
    'Electrical',
    'Body Parts',
    'Filters',
    'Fluids',
    'Tires',
    'Others',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Inventory Management",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green, Colors.lightGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: _showInventoryStats,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.lightGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by part name or number...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                
                // Category Filter Chips
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          backgroundColor: Colors.white.withOpacity(0.3),
                          selectedColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.green : Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          
          // Summary Cards
          Padding(
            padding: const EdgeInsets.all(16),
            child: StreamBuilder<QuerySnapshot>(
              stream: inventoryCollection.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }
                
                final items = snapshot.data!.docs;
                final totalItems = items.length;
                final totalValue = items.fold<double>(
                  0,
                  (sum, doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return sum + 
                      ((data['quantity'] ?? 0) * (data['unitPrice'] ?? 0));
                  },
                );
                final lowStockItems = items.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return (data['quantity'] ?? 0) < (data['minStock'] ?? 10);
                }).length;
                
                return Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        'Total Items',
                        totalItems.toString(),
                        Icons.inventory,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'Total Value',
                        '₹${totalValue.toStringAsFixed(0)}',
                        Icons.currency_rupee,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'Low Stock',
                        lowStockItems.toString(),
                        Icons.warning,
                        Colors.orange,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          
          // Toggle Low Stock Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Checkbox(
                  value: _showLowStock,
                  onChanged: (value) {
                    setState(() {
                      _showLowStock = value!;
                    });
                  },
                ),
                const Text('Show Low Stock Items Only'),
                const Spacer(),
                DropdownButton<String>(
                  value: _sortBy,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'name', child: Text('Sort by Name')),
                    DropdownMenuItem(value: 'quantity', child: Text('Sort by Quantity')),
                    DropdownMenuItem(value: 'price', child: Text('Sort by Price')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _sortBy = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Inventory List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: inventoryCollection.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, 
                          size: 100, 
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No inventory items.",
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Add your first item to get started",
                          style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                var items = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  
                  // Search filter
                  if (_searchQuery.isNotEmpty) {
                    final partName = (data['partName'] ?? '').toString().toLowerCase();
                    final partNo = (data['partNo'] ?? '').toString().toLowerCase();
                    if (!partName.contains(_searchQuery) && 
                        !partNo.contains(_searchQuery)) {
                      return false;
                    }
                  }
                  
                  // Category filter
                  if (_selectedCategory != 'All' && 
                      data['category'] != _selectedCategory) {
                    return false;
                  }
                  
                  // Low stock filter
                  if (_showLowStock) {
                    final quantity = data['quantity'] ?? 0;
                    final minStock = data['minStock'] ?? 10;
                    if (quantity >= minStock) {
                      return false;
                    }
                  }
                  
                  return true;
                }).toList();
                
                // Sort items
                items.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  
                  if (_sortBy == 'name') {
                    return (aData['partName'] ?? '').toString()
                        .compareTo((bData['partName'] ?? '').toString());
                  } else if (_sortBy == 'quantity') {
                    return (bData['quantity'] ?? 0).compareTo(aData['quantity'] ?? 0);
                  } else {
                    return (bData['unitPrice'] ?? 0).compareTo(aData['unitPrice'] ?? 0);
                  }
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final doc = items[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return _InteractiveInventoryCard(
                      data: data,
                      docId: doc.id,
                      onEdit: () async {
                        // Verify password before editing
                        final verified = await _verifyPassword(context, 'Edit');
                        if (verified) {
                          _showEditItemDialog(doc.id, data);
                        }
                      },
                      onDelete: () async {
                        // Verify password before deleting
                        final verified = await _verifyPassword(context, 'Delete');
                        if (verified) {
                          _deleteItem(doc.id);
                        }
                      },
                      onAdjustStock: () => _showStockAdjustmentDialog(doc.id, data),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddItemDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
        backgroundColor: Colors.green,
        elevation: 6,
      ),
    );
  }

  // Password verification dialog
  Future<bool> _verifyPassword(BuildContext context, String actionType) async {
    final passwordController = TextEditingController();
    bool obscureText = true;
    
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.lock, color: Colors.orange),
              const SizedBox(width: 8),
              Text('Enter Password to $actionType'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Admin password is required to proceed',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: passwordController,
                obscureText: obscureText,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.key),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureText ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        obscureText = !obscureText;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final storedPassword = prefs.getString('userPassword') ?? adminPassword;
                if (passwordController.text == storedPassword ||
                    passwordController.text == adminPassword) {
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Incorrect password!'),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
              child: const Text('Verify', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    ) ?? false;
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog() {
    final formKey = GlobalKey<FormState>();
    final partNoController = TextEditingController();
    final partNameController = TextEditingController();
    final qtyController = TextEditingController();
    final minStockController = TextEditingController(text: '10');
    final priceController = TextEditingController();
    final supplierController = TextEditingController();
    final locationController = TextEditingController();
    final notesController = TextEditingController();
    String selectedCategory = 'Others';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.add_circle_outline, color: Colors.green),
            SizedBox(width: 8),
            Text("Add Inventory Item"),
          ],
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: partNoController,
                  decoration: InputDecoration(
                    labelText: 'Part Number',
                    prefixIcon: const Icon(Icons.tag),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Enter Part No' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: partNameController,
                  decoration: InputDecoration(
                    labelText: 'Part Name',
                    prefixIcon: const Icon(Icons.inventory_2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Enter Part Name' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: _categories.skip(1).map((cat) {
                    return DropdownMenuItem(value: cat, child: Text(cat));
                  }).toList(),
                  onChanged: (value) {
                    selectedCategory = value!;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: qtyController,
                        decoration: InputDecoration(
                          labelText: 'Quantity',
                          prefixIcon: const Icon(Icons.numbers),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || int.tryParse(v) == null
                            ? 'Enter valid number'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: minStockController,
                        decoration: InputDecoration(
                          labelText: 'Min Stock',
                          prefixIcon: const Icon(Icons.warning_amber),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceController,
                  decoration: InputDecoration(
                    labelText: 'Unit Price (₹)',
                    prefixIcon: const Icon(Icons.currency_rupee),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || double.tryParse(v) == null
                      ? 'Enter valid price'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: supplierController,
                  decoration: InputDecoration(
                    labelText: 'Supplier Name',
                    prefixIcon: const Icon(Icons.business),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: 'Storage Location',
                    prefixIcon: const Icon(Icons.location_on),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesController,
                  decoration: InputDecoration(
                    labelText: 'Notes (Optional)',
                    prefixIcon: const Icon(Icons.note),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await inventoryCollection.add({
                  'partNo': partNoController.text.trim(),
                  'partName': partNameController.text.trim(),
                  'category': selectedCategory,
                  'quantity': int.parse(qtyController.text.trim()),
                  'minStock': int.parse(minStockController.text.trim()),
                  'unitPrice': double.parse(priceController.text.trim()),
                  'supplier': supplierController.text.trim(),
                  'location': locationController.text.trim(),
                  'notes': notesController.text.trim(),
                  'timestamp': FieldValue.serverTimestamp(),
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Item added successfully!"),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text("Add Item"),
          ),
        ],
      ),
    );
  }

  void _showEditItemDialog(String docId, Map<String, dynamic> data) {
    final formKey = GlobalKey<FormState>();
    final partNoController = TextEditingController(text: data['partNo']);
    final partNameController = TextEditingController(text: data['partName']);
    final qtyController = TextEditingController(text: data['quantity'].toString());
    final minStockController = TextEditingController(text: (data['minStock'] ?? 10).toString());
    final priceController = TextEditingController(text: data['unitPrice'].toString());
    final supplierController = TextEditingController(text: data['supplier'] ?? '');
    final locationController = TextEditingController(text: data['location'] ?? '');
    final notesController = TextEditingController(text: data['notes'] ?? '');
    String selectedCategory = data['category'] ?? 'Others';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.edit, color: Colors.blue),
            SizedBox(width: 8),
            Text("Edit Item"),
          ],
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: partNoController,
                  decoration: InputDecoration(
                    labelText: 'Part Number',
                    prefixIcon: const Icon(Icons.tag),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Enter Part No' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: partNameController,
                  decoration: InputDecoration(
                    labelText: 'Part Name',
                    prefixIcon: const Icon(Icons.inventory_2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Enter Part Name' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _categories.skip(1).map((cat) {
                    return DropdownMenuItem(value: cat, child: Text(cat));
                  }).toList(),
                  onChanged: (value) {
                    selectedCategory = value!;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: qtyController,
                        decoration: InputDecoration(
                          labelText: 'Quantity',
                          prefixIcon: const Icon(Icons.numbers),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || int.tryParse(v) == null
                            ? 'Enter valid number'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: minStockController,
                        decoration: InputDecoration(
                          labelText: 'Min Stock',
                          prefixIcon: const Icon(Icons.warning_amber),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceController,
                  decoration: InputDecoration(
                    labelText: 'Unit Price (₹)',
                    prefixIcon: const Icon(Icons.currency_rupee),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || double.tryParse(v) == null
                      ? 'Enter valid price'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: supplierController,
                  decoration: InputDecoration(
                    labelText: 'Supplier Name',
                    prefixIcon: const Icon(Icons.business),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: 'Storage Location',
                    prefixIcon: const Icon(Icons.location_on),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesController,
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    prefixIcon: const Icon(Icons.note),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await inventoryCollection.doc(docId).update({
                  'partNo': partNoController.text.trim(),
                  'partName': partNameController.text.trim(),
                  'category': selectedCategory,
                  'quantity': int.parse(qtyController.text.trim()),
                  'minStock': int.parse(minStockController.text.trim()),
                  'unitPrice': double.parse(priceController.text.trim()),
                  'supplier': supplierController.text.trim(),
                  'location': locationController.text.trim(),
                  'notes': notesController.text.trim(),
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Item updated successfully!"),
                    backgroundColor: Colors.blue,
                  ),
                );
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _showStockAdjustmentDialog(String docId, Map<String, dynamic> data) {
    final qtyController = TextEditingController();
    String adjustmentType = 'add'; // add or remove
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.adjust, color: Colors.orange),
            SizedBox(width: 8),
            Text("Adjust Stock"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${data['partName']}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text('Current Stock: ${data['quantity']}'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: adjustmentType,
              decoration: InputDecoration(
                labelText: 'Adjustment Type',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              items: const [
                DropdownMenuItem(value: 'add', child: Text('Add Stock')),
                DropdownMenuItem(value: 'remove', child: Text('Remove Stock')),
                DropdownMenuItem(value: 'set', child: Text('Set Stock')),
              ],
              onChanged: (value) {
                adjustmentType = value!;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: qtyController,
              decoration: InputDecoration(
                labelText: 'Quantity',
                prefixIcon: const Icon(Icons.numbers),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: 'Reason',
                prefixIcon: const Icon(Icons.note),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final adjustQty = int.tryParse(qtyController.text.trim()) ?? 0;
              final currentQty = data['quantity'] ?? 0;
              int newQty = currentQty;

              if (adjustmentType == 'add') {
                newQty = currentQty + adjustQty;
              } else if (adjustmentType == 'remove') {
                newQty = currentQty - adjustQty;
                if (newQty < 0) newQty = 0;
              } else {
                newQty = adjustQty;
              }

              await inventoryCollection.doc(docId).update({
                'quantity': newQty,
              });

              // Log the adjustment
              await FirebaseFirestore.instance.collection('stock_adjustments').add({
                'itemId': docId,
                'partName': data['partName'],
                'type': adjustmentType,
                'quantity': adjustQty,
                'previousStock': currentQty,
                'newStock': newQty,
                'reason': reasonController.text.trim(),
                'timestamp': FieldValue.serverTimestamp(),
              });

              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Stock adjusted successfully!"),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text("Adjust"),
          ),
        ],
      ),
    );
  }

  void _deleteItem(String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text("Delete Item"),
          ],
        ),
        content: const Text("Are you sure you want to delete this item?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              await inventoryCollection.doc(docId).delete();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Item deleted successfully!"),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.filter_list, color: Colors.green),
            SizedBox(width: 8),
            Text("Filter & Sort"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sort By',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            RadioListTile<String>(
              title: const Text('Name'),
              value: 'name',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
                Navigator.pop(ctx);
              },
            ),
            RadioListTile<String>(
              title: const Text('Quantity'),
              value: 'quantity',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
                Navigator.pop(ctx);
              },
            ),
            RadioListTile<String>(
              title: const Text('Price'),
              value: 'price',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
                Navigator.pop(ctx);
              },
            ),
            const Divider(),
            CheckboxListTile(
              title: const Text('Show Low Stock Only'),
              value: _showLowStock,
              onChanged: (value) {
                setState(() {
                  _showLowStock = value!;
                });
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _showInventoryStats() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.analytics, color: Colors.blue),
            SizedBox(width: 8),
            Text("Inventory Statistics"),
          ],
        ),
        content: StreamBuilder<QuerySnapshot>(
          stream: inventoryCollection.snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }

            final items = snapshot.data!.docs;
            final totalItems = items.length;
            final totalValue = items.fold<double>(
              0,
              (sum, doc) {
                final data = doc.data() as Map<String, dynamic>;
                return sum + ((data['quantity'] ?? 0) * (data['unitPrice'] ?? 0));
              },
            );
            final lowStockItems = items.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return (data['quantity'] ?? 0) < (data['minStock'] ?? 10);
            }).length;
            final outOfStock = items.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return (data['quantity'] ?? 0) == 0;
            }).length;

            // Category breakdown
            final categoryCount = <String, int>{};
            for (var doc in items) {
              final data = doc.data() as Map<String, dynamic>;
              final category = data['category'] ?? 'Others';
              categoryCount[category] = (categoryCount[category] ?? 0) + 1;
            }

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatRow('Total Items', totalItems.toString(), Icons.inventory),
                  _buildStatRow('Total Value', '₹${totalValue.toStringAsFixed(2)}', Icons.currency_rupee),
                  _buildStatRow('Low Stock Items', lowStockItems.toString(), Icons.warning, Colors.orange),
                  _buildStatRow('Out of Stock', outOfStock.toString(), Icons.error, Colors.red),
                  const Divider(height: 24),
                  const Text(
                    'Category Breakdown',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ...categoryCount.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              entry.value.toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, [Color? color]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color ?? Colors.green, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _InteractiveInventoryCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final String docId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAdjustStock;

  const _InteractiveInventoryCard({
    required this.data,
    required this.docId,
    required this.onEdit,
    required this.onDelete,
    required this.onAdjustStock,
  });

  @override
  State<_InteractiveInventoryCard> createState() =>
      _InteractiveInventoryCardState();
}

class _InteractiveInventoryCardState extends State<_InteractiveInventoryCard> {
  double _scale = 1.0;
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final quantity = widget.data['quantity'] ?? 0;
    final minStock = widget.data['minStock'] ?? 10;
    final isLowStock = quantity < minStock;
    final isOutOfStock = quantity == 0;
    final totalValue = quantity * (widget.data['unitPrice'] ?? 0);

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      onTap: () {
        setState(() {
          _showDetails = !_showDetails;
        });
      },
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isOutOfStock
                        ? Colors.red.shade100
                        : isLowStock
                            ? Colors.orange.shade100
                            : Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.inventory_2,
                    color: isOutOfStock
                        ? Colors.red
                        : isLowStock
                            ? Colors.orange
                            : Colors.green,
                    size: 32,
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.data['partName'] ?? "Unknown",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (isOutOfStock)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'OUT OF STOCK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else if (isLowStock)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'LOW STOCK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      'Part No: ${widget.data['partNo'] ?? '-'}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.category, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          widget.data['category'] ?? 'Others',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${widget.data['unitPrice'] ?? 0}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Qty: $quantity',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isOutOfStock
                            ? Colors.red
                            : isLowStock
                                ? Colors.orange
                                : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Expanded Details
              if (_showDetails)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      const SizedBox(height: 8),
                      _buildDetailRow('Supplier', widget.data['supplier'] ?? '-', Icons.business),
                      _buildDetailRow('Location', widget.data['location'] ?? '-', Icons.location_on),
                      _buildDetailRow('Min Stock', '${widget.data['minStock'] ?? 10}', Icons.warning_amber),
                      _buildDetailRow('Total Value', '₹${totalValue.toStringAsFixed(2)}', Icons.currency_rupee),
                      if (widget.data['notes'] != null && widget.data['notes'].toString().isNotEmpty)
                        _buildDetailRow('Notes', widget.data['notes'], Icons.note),
                      const SizedBox(height: 16),
                      
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onAdjustStock,
                              icon: const Icon(Icons.adjust, size: 18),
                              label: const Text('Adjust Stock'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.orange,
                                side: const BorderSide(color: Colors.orange),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onEdit,
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Edit'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.blue,
                                side: const BorderSide(color: Colors.blue),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: widget.onDelete,
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.red.shade50,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}