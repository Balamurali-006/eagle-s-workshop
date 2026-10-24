import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';


/// Splits a unified item list into pages of 20 items per page.
/// Each item must have: 'name' (String), 'qty' (String), 'amount' (double).
/// Returns a list of pages, where each page contains up to 20 items.
List<List<Map<String, dynamic>>> _splitItemsIntoPages(
  List<Map<String, dynamic>> allItems, {
  bool hasDiscount = false,
  bool hasAdvance = false,
  int itemsPerPage = 20,
}) {
  if (allItems.isEmpty) return [[]];
  final List<List<Map<String, dynamic>>> pages = [];
  for (int i = 0; i < allItems.length; i += itemsPerPage) {
    final end = (i + itemsPerPage < allItems.length) ? i + itemsPerPage : allItems.length;
    pages.add(allItems.sublist(i, end));
  }
  return pages;
}



class EditQuotationScreen extends StatefulWidget {
  final String quotationId;
  final Map<String, dynamic> quotationData;

  const EditQuotationScreen({
    super.key,
    required this.quotationId,
    required this.quotationData,
  });

  @override
  State<EditQuotationScreen> createState() => _EditQuotationScreenState();
}

class _EditQuotationScreenState extends State<EditQuotationScreen> {
  List<Map<String, dynamic>> spareItems = [];
  List<Map<String, dynamic>> serviceItems = [];
  late TextEditingController discountController;
  late TextEditingController gstController;
  late TextEditingController kmController;

  @override
  void initState() {
    super.initState();
    // Initialize with existing data
    spareItems = List<Map<String, dynamic>>.from(widget.quotationData['spareItems'] ?? []);
    serviceItems = List<Map<String, dynamic>>.from(widget.quotationData['serviceItems'] ?? []);
    discountController = TextEditingController(text: (widget.quotationData['discount'] ?? 0).toString());
    gstController = TextEditingController(text: (widget.quotationData['gstPercent'] ?? 18).toString());
    kmController = TextEditingController(text: widget.quotationData['km']?.toString() ?? '');
    // If km not stored, fetch from linked job card's odometerReading
    if (kmController.text.isEmpty) {
      final jobCardId = widget.quotationData['jobCardId']?.toString() ?? '';
      if (jobCardId.isNotEmpty) {
        FirebaseFirestore.instance.collection('jobCards').doc(jobCardId).get().then((doc) {
          if (doc.exists && mounted) {
            final reading = doc.data()?['odometerReading']?.toString() ?? '';
            if (reading.isNotEmpty) setState(() => kmController.text = reading);
          }
        });
      }
    }
  }

  double get sparesTotal => spareItems.fold(0.0, (sum, item) => sum + (item['total'] as num).toDouble());
  double get servicesTotal => serviceItems.fold(0.0, (sum, item) => sum + (item['total'] as num).toDouble());
  double get subtotal => sparesTotal + servicesTotal;
  double get discount => double.tryParse(discountController.text) ?? 0;
  double get gstPercent => double.tryParse(gstController.text) ?? 0;
  double get gstAmount => (subtotal - discount) * (gstPercent / 100);
  double get grandTotal => subtotal - discount + gstAmount;
  double get advancePayment => double.tryParse(widget.quotationData['advancePayment']?.toString() ?? '0') ?? 0;
  double get balanceAmount => grandTotal - advancePayment;

  @override
  void dispose() {
    discountController.dispose();
    gstController.dispose();
    kmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Quotation'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple, Colors.deepPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.purple.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.quotationData['customerName'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${widget.quotationData['vehicleNumber']} - ${widget.quotationData['vehicleBrand']} ${widget.quotationData['vehicleModel']}'),
                Text('Mobile: ${widget.quotationData['mobile']}'),
                const SizedBox(height: 8),
                TextField(
                  controller: kmController,
                  decoration: const InputDecoration(
                    labelText: 'Kilometre (KM)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.speed),
                    hintText: 'Enter current km reading',
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                  ),
                  keyboardType: TextInputType.number,
                ),
                if (advancePayment > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(4)),
                    child: Text('Advance Paid: ₹${advancePayment.toStringAsFixed(2)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Spare Parts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ElevatedButton.icon(onPressed: _addSpareItem, icon: const Icon(Icons.add, size: 18), label: const Text('Add Spare'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (spareItems.isEmpty)
                    Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('No spare parts added', style: TextStyle(color: Colors.grey[600]))))
                  else
                    ...spareItems.map((item) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: Colors.blue.shade100, child: const Icon(Icons.build, color: Colors.blue)),
                        title: Text(item['name'] ?? ''),
                        subtitle: Text('Qty: ${item['quantity']} × ₹${item['price']} = ₹${item['total']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => _editSpareItem(item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(context, () => setState(() => spareItems.remove(item))),
                            ),
                          ],
                        ),
                      ),
                    )),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ElevatedButton.icon(onPressed: _addServiceItem, icon: const Icon(Icons.add, size: 18), label: const Text('Add Service'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (serviceItems.isEmpty)
                    Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('No services added', style: TextStyle(color: Colors.grey[600]))))
                  else
                    ...serviceItems.map((item) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: Colors.orange.shade100, child: const Icon(Icons.settings, color: Colors.orange)),
                        title: Text(item['name'] ?? ''),
                        subtitle: Text('Charge: ₹${item['charge']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => _editServiceItem(item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(context, () => setState(() => serviceItems.remove(item))),
                            ),
                          ],
                        ),
                      ),
                    )),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                    child: Column(
                      children: [
                        _buildCalculationRow('Spares Total', sparesTotal),
                        _buildCalculationRow('Services Total', servicesTotal),
                        const Divider(),
                        _buildCalculationRow('Subtotal', subtotal, bold: true),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: discountController, decoration: const InputDecoration(labelText: 'Discount (₹)', border: OutlineInputBorder(), filled: true, fillColor: Colors.white), keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
                            const SizedBox(width: 12),
                            Expanded(child: TextField(controller: gstController, decoration: const InputDecoration(labelText: 'GST (%)', border: OutlineInputBorder(), filled: true, fillColor: Colors.white), keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildCalculationRow('Discount', discount, isNegative: true),
                        _buildCalculationRow('GST ($gstPercent%)', gstAmount),
                        const Divider(thickness: 2),
                        _buildCalculationRow('Grand Total', grandTotal, bold: true, large: true),
                        if (advancePayment > 0) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.shade200)),
                            child: Column(
                              children: [
                                _buildCalculationRow('Advance Paid', advancePayment, isNegative: true, color: Colors.green.shade800),
                                const Divider(),
                                _buildCalculationRow('Balance Amount', balanceAmount, bold: true, large: true, color: Colors.purple),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10, offset: const Offset(0, -2))]),
            child: Row(
              children: [
                Expanded(child: OutlinedButton.icon(onPressed: _updateQuotation, icon: const Icon(Icons.save), label: const Text('Update'), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: Colors.purple, width: 2)))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton.icon(onPressed: _updateAndPrint, icon: const Icon(Icons.print), label: const Text('Update & Print'), style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, padding: const EdgeInsets.symmetric(vertical: 16)))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationRow(String label, double amount, {bool bold = false, bool large = false, bool isNegative = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: large ? 18 : 14, fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: color)),
          Text('${isNegative ? '-' : ''}₹${amount.toStringAsFixed(2)}', style: TextStyle(fontSize: large ? 18 : 14, fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: color ?? (isNegative ? Colors.red : Colors.black))),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _editSpareItem(Map<String, dynamic> item) {
    final nameController = TextEditingController(text: item['name']);
    final qtyController = TextEditingController(text: item['quantity'].toString());
    final priceController = TextEditingController(text: item['price'].toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Spare Part'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Spare Name', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: qtyController, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder()), keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price per unit', border: OutlineInputBorder()), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text) ?? 0;
              final price = double.tryParse(priceController.text) ?? 0;
              if (nameController.text.isEmpty || qty <= 0 || price <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields correctly')));
                return;
              }
              setState(() {
                item['name'] = nameController.text;
                item['quantity'] = qty;
                item['price'] = price;
                item['total'] = qty * price;
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Spare updated!'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _editServiceItem(Map<String, dynamic> item) {
    final nameController = TextEditingController(text: item['name']);
    final chargeController = TextEditingController(text: item['charge'].toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Service'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Service Name', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: chargeController, decoration: const InputDecoration(labelText: 'Service Charge', border: OutlineInputBorder()), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final charge = double.tryParse(chargeController.text) ?? 0;
              if (nameController.text.isEmpty || charge <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields correctly')));
                return;
              }
              setState(() {
                item['name'] = nameController.text;
                item['charge'] = charge;
                item['total'] = charge;
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service updated!'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _addSpareItem() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Spare Part'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: double.maxFinite, child: ElevatedButton.icon(onPressed: () { Navigator.pop(ctx); _selectFromInventory(); }, icon: const Icon(Icons.inventory), label: const Text('Select from Inventory'), style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)))),
            const SizedBox(height: 12),
            SizedBox(width: double.maxFinite, child: OutlinedButton.icon(onPressed: () { Navigator.pop(ctx); _addCustomSpare(); }, icon: const Icon(Icons.add_circle_outline), label: const Text('Add Custom Spare'), style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)))),
          ],
        ),
      ),
    );
  }

  Future<void> _selectFromInventory() async {
    final inventorySnapshot = await FirebaseFirestore.instance.collection('inventory').where('quantity', isGreaterThan: 0).get();
    if (!mounted) return;
    if (inventorySnapshot.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No items available in inventory')));
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select from Inventory'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: inventorySnapshot.docs.length,
            itemBuilder: (context, index) {
              final doc = inventorySnapshot.docs[index];
              final data = doc.data();
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.blue.shade100, child: const Icon(Icons.inventory_2, color: Colors.blue)),
                  title: Text(data['partName'] ?? ''),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Part No: ${data['partNo'] ?? '-'}'), Text('Available: ${data['quantity']} | Price: ₹${data['unitPrice']}')]),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () { Navigator.pop(ctx); _showQuantityDialog(doc.id, data); },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showQuantityDialog(String inventoryId, Map<String, dynamic> inventoryData) {
    final qtyController = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add ${inventoryData['partName']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Available:'), Text('${inventoryData['quantity']} units', style: const TextStyle(fontWeight: FontWeight.bold))]),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Price per unit:'), Text('₹${inventoryData['unitPrice']}', style: const TextStyle(fontWeight: FontWeight.bold))]),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(controller: qtyController, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), prefixIcon: Icon(Icons.shopping_cart)), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text) ?? 0;
              if (qty <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid quantity'))); return; }
              if (qty > inventoryData['quantity']) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Insufficient quantity in inventory'))); return; }
              setState(() {
                spareItems.add({'inventoryId': inventoryId, 'name': inventoryData['partName'], 'partNo': inventoryData['partNo'], 'quantity': qty, 'price': inventoryData['unitPrice'], 'total': qty * (inventoryData['unitPrice'] ?? 0), 'fromInventory': true});
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Spare part added successfully!'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addCustomSpare() {
    final nameController = TextEditingController();
    final partNoController = TextEditingController();
    final qtyController = TextEditingController();
    final priceController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Spare'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Spare Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.build))),
              const SizedBox(height: 12),
              TextField(controller: partNoController, decoration: const InputDecoration(labelText: 'Part Number (Optional)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.numbers))),
              const SizedBox(height: 12),
              TextField(controller: qtyController, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), prefixIcon: Icon(Icons.shopping_cart)), keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price per unit', border: OutlineInputBorder(), prefixIcon: Icon(Icons.currency_rupee)), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text) ?? 0;
              final price = double.tryParse(priceController.text) ?? 0;
              if (nameController.text.isEmpty || qty <= 0 || price <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields correctly'))); return; }
              setState(() {
                spareItems.add({'name': nameController.text, 'partNo': partNoController.text.isEmpty ? '-' : partNoController.text, 'quantity': qty, 'price': price, 'total': qty * price, 'fromInventory': false});
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Custom spare added successfully!'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addServiceItem() {
    final nameController = TextEditingController();
    final chargeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Service'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Service Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.settings), hintText: 'e.g., Engine Oil Change')),
            const SizedBox(height: 12),
            TextField(controller: chargeController, decoration: const InputDecoration(labelText: 'Service Charge', border: OutlineInputBorder(), prefixIcon: Icon(Icons.currency_rupee)), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final charge = double.tryParse(chargeController.text) ?? 0;
              if (nameController.text.isEmpty || charge <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields correctly'))); return; }
              setState(() {
                serviceItems.add({'name': nameController.text, 'charge': charge, 'total': charge});
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service added successfully!'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateQuotation() async {
    if (spareItems.isEmpty && serviceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one spare part or service'), backgroundColor: Colors.red));
      return;
    }
    try {
      showDialog(context: context, barrierDismissible: false, builder: (ctx) => const Center(child: Card(child: Padding(padding: EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Updating quotation...')])))));

      await FirebaseFirestore.instance.collection('quotations').doc(widget.quotationId).update({
        'spareItems': spareItems,
        'serviceItems': serviceItems,
        'sparesTotal': sparesTotal,
        'servicesTotal': servicesTotal,
        'subtotal': subtotal,
        'discount': discount,
        'gstPercent': gstPercent,
        'gstAmount': gstAmount,
        'grandTotal': grandTotal,
        'balanceAmount': balanceAmount,
        'km': kmController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quotation updated successfully!'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _updateAndPrint() async {
    if (spareItems.isEmpty && serviceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one spare part or service'), backgroundColor: Colors.red));
      return;
    }
    try {
      showDialog(context: context, barrierDismissible: false, builder: (ctx) => const Center(child: Card(child: Padding(padding: EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Preparing quotation...')])))));

      await FirebaseFirestore.instance.collection('quotations').doc(widget.quotationId).update({
        'spareItems': spareItems,
        'serviceItems': serviceItems,
        'sparesTotal': sparesTotal,
        'servicesTotal': servicesTotal,
        'subtotal': subtotal,
        'discount': discount,
        'gstPercent': gstPercent,
        'gstAmount': gstAmount,
        'grandTotal': grandTotal,
        'balanceAmount': balanceAmount,
        'km': kmController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        await _generatePDF();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _generatePDF() async {
    final pdf = pw.Document();
    final km = kmController.text.trim();
    final createdDate = widget.quotationData['createdAt'] != null
        ? (widget.quotationData['createdAt'] as Timestamp).toDate()
        : DateTime.now();

    final allItems = [
      ...spareItems.map((e) => {
        'name': e['name'] ?? '', 'qty': '${e['quantity']}', 'amount': (e['total'] as num).toDouble(),
      }),
      ...serviceItems.map((e) => {
        'name': e['name'] ?? '', 'qty': '-', 'amount': (e['charge'] as num).toDouble(),
      }),
    ];

    final pages = _splitItemsIntoPages(allItems, hasDiscount: discount > 0, hasAdvance: advancePayment > 0);
    final List<double> pageStartTotals = [0.0];
    for (int p = 0; p < pages.length - 1; p++) {
      pageStartTotals.add(pageStartTotals[p] + pages[p].fold(0.0, (s, it) => s + (it['amount'] as double)));
    }

    for (int pi = 0; pi < pages.length; pi++) {
      final isFirst = pi == 0;
      final isLast  = pi == pages.length - 1;
      final pageItems = pages[pi];
      final bfTotal = pageStartTotals[pi];
      final cfTotal = bfTotal + pageItems.fold(0.0, (s, it) => s + (it['amount'] as double));
      int startNo = 0;
      for (int j = 0; j < pi; j++) startNo += pages[j].length;

      final isFullPageWithoutTotals = !isLast;
      final double itemPadV = isFullPageWithoutTotals
          ? 7.5
          : (isFirst && pageItems.length > 13 ? 4.2 : 6.0);
      final double itemFontSize = isFullPageWithoutTotals ? 10.0 : 9.5;

      pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        build: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          if (isFirst) ...[
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 2)),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
                pw.Text('EAGLE AUTOMOBILES', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, letterSpacing: 1.0)),
                pw.SizedBox(height: 3),
                pw.Text('1/346 G, Ghandhi Nagar - 1, Shanmugapuram', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 1.5),
                pw.Text('Veerapandianpattanam - 628216', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 1.5),
                pw.Text('Tiruchendur Taluk, Thoothukudi district.', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 3),
                pw.Text('P.S. Mohan - Cell: 9865679726', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Container(
                  padding: const pw.EdgeInsets.only(top: 6),
                  decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.8))),
                  child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                    pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                      pw.RichText(
                        text: pw.TextSpan(children: [
                          pw.TextSpan(text: 'Name: ', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
                          pw.TextSpan(text: '${widget.quotationData['customerName']}  |  ', style: const pw.TextStyle(fontSize: 10.5)),
                          pw.TextSpan(text: 'Mobile: ', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
                          pw.TextSpan(text: '${widget.quotationData['mobile']}', style: const pw.TextStyle(fontSize: 10.5)),
                        ]),
                      ),
                      pw.SizedBox(height: 3),
                      pw.RichText(
                        text: pw.TextSpan(children: [
                          pw.TextSpan(text: 'Vehicle: ', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
                          pw.TextSpan(text: '${widget.quotationData['vehicleNumber']} - ${widget.quotationData['vehicleBrand']} ${widget.quotationData['vehicleModel']}', style: const pw.TextStyle(fontSize: 10.5)),
                        ]),
                      ),
                    ])),
                    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                      if (km.isNotEmpty) ...[
                        pw.RichText(
                          text: pw.TextSpan(children: [
                            pw.TextSpan(text: 'KM: ', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
                            pw.TextSpan(text: km, style: const pw.TextStyle(fontSize: 10.5)),
                          ]),
                        ),
                        pw.SizedBox(height: 3),
                      ],
                      pw.RichText(
                        text: pw.TextSpan(children: [
                          pw.TextSpan(text: 'Date: ', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
                          pw.TextSpan(text: DateFormat('dd/MM/yyyy').format(createdDate), style: const pw.TextStyle(fontSize: 10.5)),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ),
            pw.SizedBox(height: 8),
          ],
          pw.Container(decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 1)),
            child: pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black, width: 1),
              columnWidths: const {0: pw.FlexColumnWidth(0.8), 1: pw.FlexColumnWidth(4.5), 2: pw.FlexColumnWidth(1.2), 3: pw.FlexColumnWidth(2)},
              children: [
                if (!isFirst) pw.TableRow(decoration: const pw.BoxDecoration(color: PdfColors.grey200), children: [
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('', style: pw.TextStyle(fontSize: itemFontSize))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('Brought Forward', style: pw.TextStyle(fontSize: itemFontSize, fontWeight: pw.FontWeight.bold, fontStyle: pw.FontStyle.italic))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('', style: pw.TextStyle(fontSize: itemFontSize))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('Rs.${bfTotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: itemFontSize, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
                ]),
                pw.TableRow(children: [
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: isFullPageWithoutTotals ? 7.0 : 4.5), child: pw.Text('NO.', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: isFullPageWithoutTotals ? 10.5 : 9.5))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: isFullPageWithoutTotals ? 7.0 : 4.5), child: pw.Text('Particular', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: isFullPageWithoutTotals ? 10.5 : 9.5))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: isFullPageWithoutTotals ? 7.0 : 4.5), child: pw.Text('QTY', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: isFullPageWithoutTotals ? 10.5 : 9.5), textAlign: pw.TextAlign.center)),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: isFullPageWithoutTotals ? 7.0 : 4.5), child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: isFullPageWithoutTotals ? 10.5 : 9.5), textAlign: pw.TextAlign.right)),
                ]),
                ...pageItems.asMap().entries.map((e) => pw.TableRow(children: [
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('${startNo + e.key + 1}', style: pw.TextStyle(fontSize: itemFontSize))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text(e.value['name'], style: pw.TextStyle(fontSize: itemFontSize))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text(e.value['qty'], style: pw.TextStyle(fontSize: itemFontSize), textAlign: pw.TextAlign.center)),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('Rs.${(e.value['amount'] as double).toStringAsFixed(2)}', style: pw.TextStyle(fontSize: itemFontSize), textAlign: pw.TextAlign.right)),
                ])),
                if (!isLast) pw.TableRow(decoration: const pw.BoxDecoration(color: PdfColors.grey200), children: [
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('', style: pw.TextStyle(fontSize: itemFontSize))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('Carried Forward', style: pw.TextStyle(fontSize: itemFontSize, fontWeight: pw.FontWeight.bold, fontStyle: pw.FontStyle.italic))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('', style: pw.TextStyle(fontSize: itemFontSize))),
                  pw.Padding(padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: itemPadV), child: pw.Text('Rs.${cfTotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: itemFontSize, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
                ]),
              ],
            )),
          if (isLast) ...[
            pw.SizedBox(height: 8),
            pw.Container(decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 1)), child: pw.Column(children: [
              pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 9.5)), pw.Text('Rs.${subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold))])),
              if (discount > 0) pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Discount', style: const pw.TextStyle(fontSize: 9.5)), pw.Text('-Rs.${discount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold))])),
              pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 2))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('GST ($gstPercent%)', style: const pw.TextStyle(fontSize: 9.5)), pw.Text('Rs.${gstAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold))])),
              pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6), color: PdfColors.grey300, child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('GRAND TOTAL', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)), pw.Text('Rs.${grandTotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))])),
              if (advancePayment > 0) ...[
                pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Advance Paid', style: const pw.TextStyle(fontSize: 9.5)), pw.Text('-Rs.${advancePayment.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold))])),
                pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6), color: PdfColors.grey200, child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('BALANCE AMOUNT', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)), pw.Text('Rs.${balanceAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))])),
              ],
            ])),
            pw.SizedBox(height: 10),
            pw.Spacer(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Thank You for Choosing Us!', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text('We value your trust and look forward to serving you again.', style: pw.TextStyle(fontSize: 8.5, fontStyle: pw.FontStyle.italic)),
                    pw.SizedBox(height: 2),
                    pw.Text('-- Visit Again --', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.blue700)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Container(
                      width: 140,
                      decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black))),
                      padding: const pw.EdgeInsets.only(top: 4),
                      child: pw.Text('Signature', style: const pw.TextStyle(fontSize: 9.5), textAlign: pw.TextAlign.center),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ]),
      ));
    }
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quotation updated and printed!'), backgroundColor: Colors.green));
    }
  }

}