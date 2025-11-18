import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/billing.dart'; // import the PDF generator
import 'package:intl/intl.dart'; // for formatting date

class ServiceLogScreen extends StatelessWidget {
  const ServiceLogScreen({super.key});

  String formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '-';
    final date = timestamp.toDate();
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final CollectionReference serviceLogCollection =
        FirebaseFirestore.instance.collection('serviceLog');

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: const Text(
          "Service Log",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.lightBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 6,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: serviceLogCollection
            .orderBy('completedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No completed jobs found.",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final completedJobs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: completedJobs.length,
            itemBuilder: (context, index) {
              final data =
                  completedJobs[index].data()! as Map<String, dynamic>;

              return _InteractiveServiceCard(
                data: data,
                onGenerateBill: () {
                  final vehicleDataForPdf = {
                    'jobNo': data['jobNo'] ?? '-',
                    'date': formatTimestamp(data['completedAt'] as Timestamp?),
                    'carRegistration': data['carRegistration'] ?? '-',
                    'carMake': data['carMake'] ?? '-',
                    'carModel': data['carModel'] ?? '-',
                    'mileage': data['mileage'] ?? '-',
                    'customerName': data['customerName'] ?? '-',
                    'reportDefect': data['report'] ?? '-',
                    'labour': data['labour'] ?? 0,
                    'partsUsed': data['partsUsed'] ?? 0,
                    'totalAmount': data['totalAmount'] ?? 0,
                    'advance': data['advance'] ?? 0,
                    'balance': data['balance'] ?? 0,
                  };
                  generateBill(vehicleDataForPdf);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _InteractiveServiceCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback onGenerateBill;

  const _InteractiveServiceCard({
    required this.data,
    required this.onGenerateBill,
  });

  @override
  State<_InteractiveServiceCard> createState() =>
      _InteractiveServiceCardState();
}

class _InteractiveServiceCardState extends State<_InteractiveServiceCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            leading: const Icon(Icons.check_circle, color: Colors.green, size: 36),
            title: Text(
              "${widget.data['customerName'] ?? 'Unknown'} - ${widget.data['carModel'] ?? 'Unknown'}",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                    "Reg: ${widget.data['carRegistration'] ?? '-'} | Report: ${widget.data['report'] ?? '-'}"),
                const SizedBox(height: 2),
                Text(
                  "Completed: ${widget.data['completedAt'] != null ? DateFormat('dd MMM yyyy, hh:mm a').format((widget.data['completedAt'] as Timestamp).toDate()) : '-'}",
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
            trailing: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: const Icon(Icons.receipt_long, size: 18),
              label: const Text("Bill", style: TextStyle(fontSize: 14)),
              onPressed: widget.onGenerateBill,
            ),
          ),
        ),
      ),
    );
  }
}
