import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'vehicle.g.dart';

@HiveType(typeId: 0)
class Vehicle extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String customerName;

  @HiveField(2)
  String date;

  @HiveField(3)
  String carRegistration;

  @HiveField(4)
  String mileage;

  @HiveField(5)
  String carMake;

  @HiveField(6)
  String carModel;

  @HiveField(7)
  String report;

  Vehicle({
    required this.id,
    required this.customerName,
    required this.date,
    required this.carRegistration,
    required this.mileage,
    required this.carMake,
    required this.carModel,
    required this.report,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'date': date,
      'carRegistration': carRegistration,
      'mileage': mileage,
      'carMake': carMake,
      'carModel': carModel,
      'report': report,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }
}
