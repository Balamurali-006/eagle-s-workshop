import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> generateBill(Map<String, dynamic> vehicleData) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("EAGLE AUTOMOBILES",
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.Text("Proprietor: P.S. Mohan"),
            pw.SizedBox(height: 10),
            pw.Text("Job No: ${vehicleData['jobNo'] ?? '-'}"),
            pw.Text("Job Date: ${vehicleData['date'] ?? '-'}"),
            pw.Text("Car Registration: ${vehicleData['carRegistration'] ?? '-'}"),
            pw.Text("Car Make: ${vehicleData['carMake'] ?? '-'}"),
            pw.Text("Car Model: ${vehicleData['carModel'] ?? '-'}"),
            pw.Text("Mileage: ${vehicleData['mileage'] ?? '-'}"),
            pw.Text("Customer Name: ${vehicleData['customerName'] ?? '-'}"),
            pw.Text("Report Defect: ${vehicleData['reportDefect'] ?? '-'}"),
            pw.SizedBox(height: 10),
            pw.Text("Labour: ₹${vehicleData['labour'] ?? 0}"),
            pw.Text("Parts Used: ₹${vehicleData['partsUsed'] ?? 0}"),
            pw.Text("Total Amount: ₹${vehicleData['totalAmount'] ?? 0}"),
            pw.Text("Advance Paid: ₹${vehicleData['advance'] ?? 0}"),
            pw.Text("Balance: ₹${vehicleData['balance'] ?? 0}"),
            pw.SizedBox(height: 20),
            pw.Text("Thank you for choosing Eagle Automobiles!"),
          ],
        );
      },
    ),
  );

  await Printing.layoutPdf(onLayout: (format) async => pdf.save());
}
