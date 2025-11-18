import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/vehicle.dart';
import 'package:intl/intl.dart';

class VehicleEstimateScreen extends StatefulWidget {
  const VehicleEstimateScreen({super.key});

  @override
  State<VehicleEstimateScreen> createState() => _VehicleEstimateScreenState();
}

class _VehicleEstimateScreenState extends State<VehicleEstimateScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _regController = TextEditingController();
  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _makeController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _reportController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> saveVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final vehicle = Vehicle(
      id: _idController.text.trim(),
      customerName: _customerController.text.trim(),
      date: _dateController.text.trim(),
      carRegistration: _regController.text.trim(),
      mileage: _mileageController.text.trim(),
      carMake: _makeController.text.trim(),
      carModel: _modelController.text.trim(),
      report: _reportController.text.trim(),
    );

    try {
      // Save locally in Hive
      final box = Hive.box<Vehicle>('vehicles');
      await box.add(vehicle);

      // Save in Firebase Firestore
      await FirebaseFirestore.instance
          .collection('vehicles')
          .doc(vehicle.id)
          .set(vehicle.toMap());

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle saved successfully!')));

      _formKey.currentState!.reset();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error saving vehicle: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vehicle Estimate")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(labelText: "Unique ID"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Enter ID" : null,
              ),
              TextFormField(
                controller: _customerController,
                decoration: const InputDecoration(labelText: "Customer Name"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Enter customer name" : null,
              ),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(labelText: "Date"),
                readOnly: true,
              ),
              TextFormField(
                controller: _regController,
                decoration:
                    const InputDecoration(labelText: "Car Registration"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Enter registration no" : null,
              ),
              TextFormField(
                controller: _mileageController,
                decoration: const InputDecoration(labelText: "Mileage"),
              ),
              TextFormField(
                controller: _makeController,
                decoration: const InputDecoration(labelText: "Car Make"),
              ),
              TextFormField(
                controller: _modelController,
                decoration: const InputDecoration(labelText: "Car Model"),
              ),
              TextFormField(
                controller: _reportController,
                decoration:
                    const InputDecoration(labelText: "Report / Defect"),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSaving ? null : saveVehicle,
                child: Text(_isSaving ? "Saving..." : "Save Vehicle"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
