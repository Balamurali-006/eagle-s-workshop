import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

// Create Quotation Screen
class CreateQuotationScreen extends StatefulWidget {
  final String jobCardId;
  final Map<String, dynamic> jobCardData;

  const CreateQuotationScreen({
    super.key,
    required this.jobCardId,
    required this.jobCardData,
  });

  @override
  State<CreateQuotationScreen> createState() => _CreateQuotationScreenState();
}

class _CreateQuotationScreenState extends State<CreateQuotationScreen> {
  final List<Map<String, dynamic>> spareItems = [];
  final List<Map<String, dynamic>> serviceItems = [];
  final discountController = TextEditingController(text: '0');
  final gstController = TextEditingController(text: '18');

  double get sparesTotal => spareItems.fold(0.0, (sum, item) => sum + (item['total'] as num).toDouble());
  double get servicesTotal => serviceItems.fold(0.0, (sum, item) => sum + (item['total'] as num).toDouble());
  double get subtotal => sparesTotal + servicesTotal;
  double get discount => double.tryParse(discountController.text) ?? 0;
  double get gstPercent => double.tryParse(gstController.text) ?? 0;
  double get gstAmount => (subtotal - discount) * (gstPercent / 100);
  double get grandTotal => subtotal - discount + gstAmount;
  double get advancePayment => double.tryParse(widget.jobCardData['advancePayment']?.toString() ?? '0') ?? 0;
  double get balanceAmount => grandTotal - advancePayment;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quotation'),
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
                Text(widget.jobCardData['customerName'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${widget.jobCardData['vehicleNumber']} - ${widget.jobCardData['vehicleBrand']} ${widget.jobCardData['vehicleModel']}'),
                Text('Mobile: ${widget.jobCardData['mobile']}'),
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
                        trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => spareItems.remove(item))),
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
                        trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => serviceItems.remove(item))),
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
                Expanded(child: OutlinedButton.icon(onPressed: _saveQuotation, icon: const Icon(Icons.save), label: const Text('Save'), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: Colors.purple, width: 2)))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton.icon(onPressed: _saveAndPrint, icon: const Icon(Icons.print), label: const Text('Save & Print'), style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, padding: const EdgeInsets.symmetric(vertical: 16)))),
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

  Future<void> _saveQuotation() async {
    if (spareItems.isEmpty && serviceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one spare part or service'), backgroundColor: Colors.red));
      return;
    }
    try {
      showDialog(context: context, barrierDismissible: false, builder: (ctx) => const Center(child: Card(child: Padding(padding: EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Saving quotation...')])))));
      for (var item in spareItems) {
        if (item['fromInventory'] == true) {
          await FirebaseFirestore.instance.collection('inventory').doc(item['inventoryId']).update({'quantity': FieldValue.increment(-item['quantity'])});
        }
      }
      await FirebaseFirestore.instance.collection('quotations').add({
        'jobCardId': widget.jobCardId, 'customerName': widget.jobCardData['customerName'], 'mobile': widget.jobCardData['mobile'], 'vehicleNumber': widget.jobCardData['vehicleNumber'], 'vehicleBrand': widget.jobCardData['vehicleBrand'], 'vehicleModel': widget.jobCardData['vehicleModel'],
        'spareItems': spareItems, 'serviceItems': serviceItems, 'sparesTotal': sparesTotal, 'servicesTotal': servicesTotal, 'subtotal': subtotal, 'discount': discount, 'gstPercent': gstPercent, 'gstAmount': gstAmount, 'grandTotal': grandTotal, 'advancePayment': advancePayment, 'balanceAmount': balanceAmount,
        'status': 'Pending', 'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quotation saved successfully!'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _saveAndPrint() async {
    if (spareItems.isEmpty && serviceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one spare part or service'), backgroundColor: Colors.red));
      return;
    }
    try {
      showDialog(context: context, barrierDismissible: false, builder: (ctx) => const Center(child: Card(child: Padding(padding: EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Preparing quotation...')])))));
      for (var item in spareItems) {
        if (item['fromInventory'] == true) {
          await FirebaseFirestore.instance.collection('inventory').doc(item['inventoryId']).update({'quantity': FieldValue.increment(-item['quantity'])});
        }
      }
      await FirebaseFirestore.instance.collection('quotations').add({
        'jobCardId': widget.jobCardId, 'customerName': widget.jobCardData['customerName'], 'mobile': widget.jobCardData['mobile'], 'vehicleNumber': widget.jobCardData['vehicleNumber'], 'vehicleBrand': widget.jobCardData['vehicleBrand'], 'vehicleModel': widget.jobCardData['vehicleModel'],
        'spareItems': spareItems, 'serviceItems': serviceItems, 'sparesTotal': sparesTotal, 'servicesTotal': servicesTotal, 'subtotal': subtotal, 'discount': discount, 'gstPercent': gstPercent, 'gstAmount': gstAmount, 'grandTotal': grandTotal, 'advancePayment': advancePayment, 'balanceAmount': balanceAmount,
        'status': 'Pending', 'createdAt': FieldValue.serverTimestamp(),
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
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 2)),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text('EAGLE AUTOMOBILES', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  pw.Text('1/346 G, Ghandhi Nagar - 1, Shanmugapuram', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Veerapandianpattanam - 628216', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Tiruchendur Taluk, Thoothukudi district.', style: const pw.TextStyle(fontSize: 10)),
                  pw.SizedBox(height: 4),
                  pw.Text('P.S. Mohan - Cell: 9865679726', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Text('Name: ${widget.jobCardData['customerName']} | ${widget.jobCardData['vehicleNumber']} - ${widget.jobCardData['vehicleBrand']} ${widget.jobCardData['vehicleModel']}', style: const pw.TextStyle(fontSize: 10)),
                      ),
                      pw.Text('Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 1)),
              child: pw.Table(
                border: pw.TableBorder.all(color: PdfColors.black, width: 1),
                columnWidths: {0: const pw.FlexColumnWidth(1), 1: const pw.FlexColumnWidth(4), 2: const pw.FlexColumnWidth(1.5), 3: const pw.FlexColumnWidth(2)},
                children: [
                  pw.TableRow(children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('NO.', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Particular', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('QTY', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10), textAlign: pw.TextAlign.center)),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10), textAlign: pw.TextAlign.right)),
                  ]),
                  ...spareItems.asMap().entries.map((entry) => pw.TableRow(children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${entry.key + 1}', style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(entry.value['name'], style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${entry.value['quantity']}', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center)),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Rs.${entry.value['total'].toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right)),
                  ])),
                  ...serviceItems.asMap().entries.map((entry) => pw.TableRow(children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${entry.key + spareItems.length + 1}', style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(entry.value['name'], style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('-', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center)),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Rs.${entry.value['charge'].toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right)),
                  ])),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 1)),
              child: pw.Column(
                children: [
                  pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 11)), pw.Text('Rs.${subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))])),
                  if (discount > 0) pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Discount', style: const pw.TextStyle(fontSize: 11)), pw.Text('-Rs.${discount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))])),
                  pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 2))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('GST ($gstPercent%)', style: const pw.TextStyle(fontSize: 11)), pw.Text('Rs.${gstAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))])),
                  pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8), color: PdfColors.grey300, child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('GRAND TOTAL', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)), pw.Text('Rs.${grandTotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold))])),
                  if (advancePayment > 0) ...[
                    pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Advance Paid', style: const pw.TextStyle(fontSize: 11)), pw.Text('-Rs.${advancePayment.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))])),
                    pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8), color: PdfColors.grey200, child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('BALANCE AMOUNT', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)), pw.Text('Rs.${balanceAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold))])),
                  ],
                ],
              ),
            ),
            pw.Spacer(),
            pw.Container(padding: const pw.EdgeInsets.only(top: 30), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [pw.Column(children: [pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black))), padding: const pw.EdgeInsets.only(top: 5), child: pw.Text('Signature', style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center))])])),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quotation saved and printed successfully!'), backgroundColor: Colors.green));
    }
  }
}

// Quotation Detail Screen
class QuotationDetailScreen extends StatelessWidget {
  final String quotationId;
  final Map<String, dynamic> quotationData;

  const QuotationDetailScreen({super.key, required this.quotationId, required this.quotationData});

  @override
  Widget build(BuildContext context) {
    final spareItems = List<Map<String, dynamic>>.from(quotationData['spareItems'] ?? []);
    final serviceItems = List<Map<String, dynamic>>.from(quotationData['serviceItems'] ?? []);
    final advancePayment = quotationData['advancePayment'] ?? 0.0;
    final balanceAmount = quotationData['balanceAmount'] ?? quotationData['grandTotal'];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quotation Details'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.purple, Colors.deepPurple], begin: Alignment.topLeft, end: Alignment.bottomRight))),
        actions: [IconButton(icon: const Icon(Icons.print), onPressed: () => _generatePDF(context))],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.purple.shade50, Colors.purple.shade100])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(quotationData['customerName'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text('Mobile: ${quotationData['mobile']}', style: TextStyle(color: Colors.grey[700]))])),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: _getStatusColor(quotationData['status']), borderRadius: BorderRadius.circular(20)), child: Text(quotationData['status'] ?? 'Pending', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(children: [Icon(Icons.directions_car, color: Colors.grey[700], size: 20), const SizedBox(width: 8), Text('${quotationData['vehicleNumber']} - ${quotationData['vehicleBrand']} ${quotationData['vehicleModel']}', style: TextStyle(fontSize: 16, color: Colors.grey[800]))]),
                  if (advancePayment > 0) ...[
                    const SizedBox(height: 8),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(8)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.payment, color: Colors.green.shade800, size: 16), const SizedBox(width: 6), Text('Advance Paid: ₹${advancePayment.toStringAsFixed(2)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green.shade800))])),
                  ],
                ],
              ),
            ),
            if (spareItems.isNotEmpty) ...[
              Padding(padding: const EdgeInsets.all(16), child: Text('Spare Parts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]))),
              ...spareItems.map((item) => Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: ListTile(leading: CircleAvatar(backgroundColor: Colors.blue.shade100, child: const Icon(Icons.build, color: Colors.blue)), title: Text(item['name'] ?? ''), subtitle: Text('Qty: ${item['quantity']} × ₹${item['price']} = ₹${item['total']}'), trailing: Text('₹${item['total']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))))),
              Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [Text('Spares Total: ₹${quotationData['sparesTotal'].toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))])),
            ],
            if (serviceItems.isNotEmpty) ...[
              Padding(padding: const EdgeInsets.all(16), child: Text('Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]))),
              ...serviceItems.map((item) => Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: ListTile(leading: CircleAvatar(backgroundColor: Colors.orange.shade100, child: const Icon(Icons.settings, color: Colors.orange)), title: Text(item['name'] ?? ''), trailing: Text('₹${item['charge']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))))),
              Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [Text('Services Total: ₹${quotationData['servicesTotal'].toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))])),
            ],
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.purple.shade50, Colors.purple.shade100]), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.purple.shade200)),
              child: Column(
                children: [
                  _buildDetailRow('Subtotal', quotationData['subtotal']),
                  const Divider(),
                  _buildDetailRow('Discount', quotationData['discount'], isNegative: true),
                  _buildDetailRow('GST (${quotationData['gstPercent']}%)', quotationData['gstAmount']),
                  const Divider(thickness: 2),
                  _buildDetailRow('GRAND TOTAL', quotationData['grandTotal'], isBold: true, isLarge: true),
                  if (advancePayment > 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.shade200)),
                      child: Column(children: [_buildDetailRow('Advance Paid', advancePayment, isNegative: true, color: Colors.green.shade800), const Divider(), _buildDetailRow('BALANCE AMOUNT', balanceAmount, isBold: true, isLarge: true, color: Colors.purple)]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _generatePDF(context), backgroundColor: Colors.purple, icon: const Icon(Icons.print), label: const Text('Print Quotation')),
    );
  }

  Widget _buildDetailRow(String label, dynamic amount, {bool isBold = false, bool isLarge = false, bool isNegative = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isLarge ? 18 : 14, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
          Text('${isNegative ? '-' : ''}₹${amount.toStringAsFixed(2)}', style: TextStyle(fontSize: isLarge ? 18 : 14, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color ?? (isNegative ? Colors.red : (isBold ? Colors.purple : Colors.black)))),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'Approved': return Colors.green;
      case 'Completed': return Colors.blue;
      case 'Rejected': return Colors.red;
      default: return Colors.orange;
    }
  }

  Future<void> _generatePDF(BuildContext context) async {
    final pdf = pw.Document();
    final spareItems = List<Map<String, dynamic>>.from(quotationData['spareItems'] ?? []);
    final serviceItems = List<Map<String, dynamic>>.from(quotationData['serviceItems'] ?? []);
    final advancePayment = quotationData['advancePayment'] ?? 0.0;
    final balanceAmount = quotationData['balanceAmount'] ?? quotationData['grandTotal'];
    final subtotal = quotationData['subtotal'] ?? 0.0;
    final discount = quotationData['discount'] ?? 0.0;
    final gstPercent = quotationData['gstPercent'] ?? 0.0;
    final gstAmount = quotationData['gstAmount'] ?? 0.0;
    final grandTotal = quotationData['grandTotal'] ?? 0.0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pdfContext) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 2)),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text('EAGLE AUTOMOBILES', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  pw.Text('1/346 G, Ghandhi Nagar - 1, Shanmugapuram', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Veerapandianpattanam - 628216', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Tiruchendur Taluk, Thoothukudi district.', style: const pw.TextStyle(fontSize: 10)),
                  pw.SizedBox(height: 4),
                  pw.Text('P.S. Mohan - Cell: 9865679726', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Text('Name: ${quotationData['customerName']} | ${quotationData['vehicleNumber']} - ${quotationData['vehicleBrand']} ${quotationData['vehicleModel']}', style: const pw.TextStyle(fontSize: 10)),
                      ),
                      pw.Text('Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 1)),
              child: pw.Table(
                border: pw.TableBorder.all(color: PdfColors.black, width: 1),
                columnWidths: {0: const pw.FlexColumnWidth(1), 1: const pw.FlexColumnWidth(4), 2: const pw.FlexColumnWidth(1.5), 3: const pw.FlexColumnWidth(2)},
                children: [
                  pw.TableRow(children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('NO.', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Particular', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('QTY', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10), textAlign: pw.TextAlign.center)),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10), textAlign: pw.TextAlign.right)),
                  ]),
                  ...spareItems.asMap().entries.map((entry) => pw.TableRow(children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${entry.key + 1}', style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(entry.value['name'], style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${entry.value['quantity']}', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center)),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Rs.${entry.value['total'].toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right)),
                  ])),
                  ...serviceItems.asMap().entries.map((entry) => pw.TableRow(children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${entry.key + spareItems.length + 1}', style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(entry.value['name'], style: const pw.TextStyle(fontSize: 9))),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('-', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center)),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Rs.${entry.value['charge'].toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right)),
                  ])),
                ],
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 1)),
              child: pw.Column(
                children: [
                  pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 8)), pw.Text('Rs.${subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))])),
                  if (discount > 0) pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Discount', style: const pw.TextStyle(fontSize: 8)), pw.Text('-Rs.${discount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))])),
                  pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 2))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('GST ($gstPercent%)', style: const pw.TextStyle(fontSize: 8)), pw.Text('Rs.${gstAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))])),
                  pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8), color: PdfColors.grey300, child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('GRAND TOTAL', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)), pw.Text('Rs.${grandTotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold))])),
                  if (advancePayment > 0) ...[
                    pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 1))), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Advance Paid', style: const pw.TextStyle(fontSize: 8)), pw.Text('-Rs.${advancePayment.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))])),
                    pw.Container(padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8), color: PdfColors.grey200, child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('BALANCE AMOUNT', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)), pw.Text('Rs.${balanceAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))])),
                  ],
                ],
              ),
            ),
            pw.Spacer(),
            pw.Container(padding: const pw.EdgeInsets.only(top: 30), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [pw.Column(children: [pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black))), padding: const pw.EdgeInsets.only(top: 5), child: pw.Text('Signature', style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center))])])),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
