import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'vehicle_estimate_screen.dart';

class MyWorksScreen extends StatefulWidget {
  const MyWorksScreen({super.key});

  @override
  State<MyWorksScreen> createState() => _MyWorksScreenState();
}

class _MyWorksScreenState extends State<MyWorksScreen> {
  final CollectionReference vehiclesCollection =
      FirebaseFirestore.instance.collection('vehicles');

  // MARK JOB AS COMPLETED
  Future<void> markJobAsCompleted(
      String docId, Map<String, dynamic> data) async {
    final serviceLogCollection =
        FirebaseFirestore.instance.collection('serviceLog');

    try {
      // Add to serviceLog with completedAt timestamp
      await serviceLogCollection.add({
        ...data, // all existing vehicle details
        'completedAt': FieldValue.serverTimestamp(),
      });

      // Remove from vehicles collection
      await vehiclesCollection.doc(docId).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Job marked as completed!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to complete job: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "My Works",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 2),
            Text(
              "Ongoing Jobs",
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.redAccent, Colors.orangeAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 6,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const VehicleEstimateScreen()),
          );
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.orangeAccent,
        elevation: 6,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: vehiclesCollection
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No vehicles found.",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final vehicles = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final data = vehicles[index].data()! as Map<String, dynamic>;
              final docId = vehicles[index].id;

              return _InteractiveVehicleCard(
                data: data,
                onCompleted: () => markJobAsCompleted(docId, data),
              );
            },
          );
        },
      ),
    );
  }
}

class _InteractiveVehicleCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback onCompleted;

  const _InteractiveVehicleCard({
    required this.data,
    required this.onCompleted,
  });

  @override
  State<_InteractiveVehicleCard> createState() =>
      _InteractiveVehicleCardState();
}

class _InteractiveVehicleCardState extends State<_InteractiveVehicleCard> {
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: ListTile(
            leading: const Icon(Icons.directions_car, color: Colors.redAccent),
            title: Text(
              "${widget.data['customerName'] ?? 'Unknown'} - ${widget.data['carModel'] ?? 'Unknown'}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                    "Reg: ${widget.data['carRegistration'] ?? '-'} | Mileage: ${widget.data['mileage'] ?? '-'}"),
                if (widget.data['serviceType'] != null)
                  Text("Service: ${widget.data['serviceType']}"),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.check_circle, color: Colors.green),
              tooltip: 'Mark as Completed',
              onPressed: widget.onCompleted,
            ),
          ),
        ),
      ),
    );
  }
}
