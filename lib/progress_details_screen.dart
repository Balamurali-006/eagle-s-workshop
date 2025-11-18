import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressDetailsScreen extends StatelessWidget {
  const ProgressDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference vehiclesCollection =
        FirebaseFirestore.instance.collection('vehicles');

    return Scaffold(
      appBar: AppBar(title: const Text("Progress Details")),
      body: StreamBuilder<QuerySnapshot>(
        stream: vehiclesCollection
            .where('status', isNotEqualTo: 'Delivered') // ongoing jobs
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No ongoing jobs."));
          }

          final vehicles = snapshot.data!.docs;

          return ListView.builder(
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final data = vehicles[index].data()! as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                child: ListTile(
                  leading: const Icon(Icons.timeline),
                  title: Text("${data['customerName']} - ${data['carModel']}"),
                  subtitle: Text("Status: ${data['status'] ?? 'Received'}"),
                  trailing: Text(data['date'] ?? ""),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
