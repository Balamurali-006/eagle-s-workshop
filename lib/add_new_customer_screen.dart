import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

class AddNewCustomerScreen extends StatefulWidget {
  const AddNewCustomerScreen({super.key});

  @override
  State<AddNewCustomerScreen> createState() => _AddNewCustomerScreenState();
}

class _AddNewCustomerScreenState extends State<AddNewCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController chassisNumberController = TextEditingController();
  final TextEditingController fuelCapacityController = TextEditingController();
  final TextEditingController customerAddressController = TextEditingController();
  final TextEditingController serviceReminderController = TextEditingController();
  final TextEditingController vehicleBrandController = TextEditingController();
  final TextEditingController vehicleModelController = TextEditingController();
  final TextEditingController insuranceDateController = TextEditingController();
  final TextEditingController inDateController = TextEditingController();
  final TextEditingController odometerController = TextEditingController();
  final TextEditingController expectedOutDateController = TextEditingController();
  final TextEditingController advancePaymentController = TextEditingController();
  
  String countryCode = '+91';
  bool _isSaving = false;
  
  List<String> selectedEngineTypes = [];
  
  DateTime? selectedInsuranceDate;
  DateTime? insuranceReminderDate;
  DateTime? selectedInDate;
  DateTime? selectedExpectedOutDate;

  final List<String> vehicleBrands = [
  'MARUTI SUZUKI',
  'HYUNDAI',
  'TATA',
  'MAHINDRA',
  'HONDA',
  'TOYOTA',
  'KIA',
  'RENAULT',
  'NISSAN',
  'VOLKSWAGEN',
  'SKODA',
  'FORD',
  'CHEVROLET',
  'MG',
  'JEEP',
  'CITROEN',
  'BYD',
  'BMW',
  'MERCEDES-BENZ',
  'AUDI',
  'VOLVO',
  'LEXUS',
  'JAGUAR',
  'LAND ROVER',
  'PORSCHE',
  'MINI',
  'ISUZU',
  'FORCE MOTORS',
  'ASHOK LEYLAND',
  'FIAT',
  'DATSUN',
];

final Map<String, List<String>> vehicleModels = {
  'MARUTI SUZUKI': [
    'ALTO', 'ALTO K10', 'S-PRESSO', 'CELERIO', 'WAGON R',
    'SWIFT', 'DZIRE', 'BALENO', 'FRONX', 'BREZZA',
    'GRAND VITARA', 'XL6', 'ERTIGA', 'INVICTO', 'JIMNY',
    'IGNIS', 'EECO', 'CIAZ', 'S-CROSS', 'VITARA BREZZA',
  ],
  'HYUNDAI': [
    'GRAND I10 NIOS', 'I20', 'AURA', 'VENUE', 'VENUE N LINE',
    'CRETA', 'CRETA N LINE', 'VERNA', 'ALCAZAR', 'TUCSON',
    'EXTER', 'IONIQ 5', 'KONA ELECTRIC', 'XCENT', 'SANTRO',
  ],
  'TATA': [
    'TIAGO', 'TIAGO EV', 'TIGOR', 'TIGOR EV', 'ALTROZ',
    'PUNCH', 'PUNCH EV', 'NEXON', 'NEXON EV', 'CURVV',
    'CURVV EV', 'HARRIER', 'SAFARI', 'HEXA', 'ZEST',
    'BOLT', 'INDICA', 'INDIGO',
  ],
  'MAHINDRA': [
    'BOLERO', 'BOLERO NEO', 'SCORPIO', 'SCORPIO N',
    'XUV 3XO', 'XUV300', 'XUV500', 'XUV700',
    'THAR', 'THAR ROXX', 'MARAZZO', 'BE 6', 'XEV 9E',
    'KUV100', 'QUANTO', 'TUV300', 'VERITO',
  ],
  'HONDA': [
    'AMAZE', 'CITY', 'CITY E:HEV', 'ELEVATE',
    'JAZZ', 'WR-V', 'CIVIC', 'CR-V', 'BRIO',
    'MOBILIO', 'BR-V', 'ACCORD',
  ],
  'TOYOTA': [
    'GLANZA', 'URBAN CRUISER', 'URBAN CRUISER HYRYDER',
    'TAISOR', 'RUMION', 'INNOVA CRYSTA', 'INNOVA HYCROSS',
    'FORTUNER', 'HILUX', 'CAMRY', 'VELLFIRE',
    'COROLLA ALTIS', 'ETIOS', 'YARIS', 'LAND CRUISER',
  ],
  'KIA': [
    'SELTOS', 'SONET', 'CARENS', 'CARNIVAL',
    'EV6', 'EV9', 'SYROS',
  ],
  'RENAULT': [
    'KWID', 'TRIBER', 'KIGER', 'DUSTER',
    'LODGY', 'CAPTUR', 'FLUENCE',
  ],
  'NISSAN': [
    'MAGNITE', 'X-TRAIL', 'KICKS', 'TERRANO',
    'SUNNY', 'MICRA', 'TEANA',
  ],
  'VOLKSWAGEN': [
    'POLO', 'VENTO', 'TAIGUN', 'VIRTUS',
    'TIGUAN', 'T-ROC', 'PASSAT', 'JETTA',
  ],
  'SKODA': [
    'KUSHAQ', 'SLAVIA', 'KODIAQ', 'SUPERB',
    'OCTAVIA', 'RAPID', 'FABIA', 'KYLAQ',
  ],
  'FORD': [
    'ECOSPORT', 'ENDEAVOUR', 'FIGO', 'ASPIRE',
    'FREESTYLE', 'FIESTA', 'IKON', 'MUSTANG',
  ],
  'CHEVROLET': [
    'BEAT', 'SPARK', 'CRUZE', 'ENJOY',
    'TAVERA', 'SAIL', 'CAPTIVA', 'TRAILBLAZER',
  ],
  'MG': [
    'COMET EV', 'WINDSOR EV', 'ZS EV', 'ASTOR',
    'HECTOR', 'HECTOR PLUS', 'GLOSTER', 'M9',
  ],
  'JEEP': [
    'COMPASS', 'MERIDIAN', 'WRANGLER', 'GRAND CHEROKEE',
    'CHEROKEE', 'RENEGADE',
  ],
  'CITROEN': [
    'C3', 'EC3', 'C3 AIRCROSS', 'BASALT',
    'C5 AIRCROSS', 'AIRCROSS X',
  ],
  'BYD': [
    'ATTO 3', 'EMAX 7', 'SEAL', 'SEALION 7',
    'E6', 'SEAL U',
  ],
  'BMW': [
    '2 SERIES GRAN COUPE', '3 SERIES', '5 SERIES',
    '7 SERIES', 'X1', 'X3', 'X5', 'X7',
    'I4', 'I5', 'I7', 'IX1', 'IX',
    'M2', 'M3', 'M4', 'M5',
  ],
  'MERCEDES-BENZ': [
    'A-CLASS LIMOUSINE', 'C-CLASS', 'E-CLASS', 'S-CLASS',
    'GLA', 'GLB', 'GLC', 'GLE', 'GLS',
    'EQA', 'EQB', 'EQE SUV', 'EQS',
    'AMG GT', 'CLE COUPE',
  ],
  'AUDI': [
    'A3', 'A4', 'A6', 'A8 L',
    'Q3', 'Q5', 'Q7', 'Q8',
    'Q8 E-TRON', 'E-TRON GT', 'Q6 E-TRON',
    'RS5', 'RS Q8',
  ],
  'VOLVO': [
    'XC40', 'XC60', 'XC90', 'EX30',
    'EX40', 'EC40', 'S90',
  ],
  'LEXUS': [
    'ES', 'LS', 'NX', 'RX', 'LX',
    'LM', 'UX', 'LC',
  ],
  'JAGUAR': [
    'F-PACE', 'E-PACE', 'I-PACE',
    'XE', 'XF', 'F-TYPE',
  ],
  'LAND ROVER': [
    'DEFENDER', 'DISCOVERY', 'DISCOVERY SPORT',
    'RANGE ROVER', 'RANGE ROVER SPORT',
    'RANGE ROVER VELAR', 'RANGE ROVER EVOQUE',
  ],
  'PORSCHE': [
    '911', '718 CAYMAN', '718 BOXSTER',
    'MACAN', 'CAYENNE', 'PANAMERA', 'TAYCAN',
  ],
  'MINI': [
    'COOPER', 'COOPER S', 'COUNTRYMAN',
    'CONVERTIBLE', 'CLUBMAN',
  ],
  'ISUZU': [
    'D-MAX', 'V-CROSS', 'MU-X',
  ],
  'FORCE MOTORS': [
    'GURKHA', 'TRAX CRUISER', 'URBANIA',
    'TRAVELLER', 'CITILINE',
  ],
  'ASHOK LEYLAND': [
    'DOST', 'BADA DOST', 'PARTNER', 'MITR', 'STILE',
  ],
  'FIAT': [
    'PUNTO', 'LINEA', 'AVVENTURA', 'PALIO', 'PUNTO EVO',
  ],
  'DATSUN': [
    'GO', 'GO+', 'REDI-GO',
  ],
};

  Future<void> _saveCustomerAndCreateJob() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (selectedEngineTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one engine type'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final customerId = 'CUST_${DateTime.now().millisecondsSinceEpoch}';
      final jobCardId = 'JOB_${DateTime.now().millisecondsSinceEpoch}';
      
      // Parse advance payment (default to 0 if empty)
      final advancePayment = advancePaymentController.text.trim().isEmpty 
          ? 0.0 
          : double.parse(advancePaymentController.text.trim());
      
      final customerData = {
        'customerId': customerId,
        'firstName': firstNameController.text.trim(),
        'fullName': '${firstNameController.text.trim()}',
        'mobile': '$countryCode${mobileController.text.trim()}',
        'countryCode': countryCode,
        'vehicleNumber': vehicleNumberController.text.trim().toUpperCase(),
        'vehicleBrand': vehicleBrandController.text.trim(),
        'vehicleModel': vehicleModelController.text.trim(),
        'engineTypes': selectedEngineTypes,
        'chassisNumber': chassisNumberController.text.trim().toUpperCase(),
        'insuranceLastRenewed': selectedInsuranceDate != null 
            ? Timestamp.fromDate(selectedInsuranceDate!)
            : null,
        'insuranceReminderDate': insuranceReminderDate != null
            ? Timestamp.fromDate(insuranceReminderDate!)
            : null,
        'serviceReminder': int.parse(serviceReminderController.text.trim()),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'status': 'active',
      };

      final jobCardData = {
        'jobCardId': jobCardId,
        'customerId': customerId,
        'customerName': '${firstNameController.text.trim()}',
        'mobile': '$countryCode${mobileController.text.trim()}',
        'vehicleNumber': vehicleNumberController.text.trim().toUpperCase(),
        'vehicleBrand': vehicleBrandController.text.trim(),
        'vehicleModel': vehicleModelController.text.trim(),
        'engineTypes': selectedEngineTypes,
        'chassisNumber': chassisNumberController.text.trim().toUpperCase(),
        'jobStatus': 'Open Job',
        'inDate': selectedInDate != null ? Timestamp.fromDate(selectedInDate!) : FieldValue.serverTimestamp(),
        'odometerReading': int.parse(odometerController.text.trim()),
        'expectedOutDate': selectedExpectedOutDate != null ? Timestamp.fromDate(selectedExpectedOutDate!) : null,
        'advancePayment': advancePayment,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'serviceDetails': '',
        'estimatedCost': 0,
        'actualCost': 0,
        'notes': '',
      };

      await FirebaseFirestore.instance
          .collection('customers')
          .doc(customerId)
          .set(customerData);

      await FirebaseFirestore.instance
          .collection('jobCards')
          .doc(jobCardId)
          .set(jobCardData);

      final customerBox = await Hive.openBox('customers');
      await customerBox.put(customerId, {
        'customerId': customerId,
        'firstName': firstNameController.text.trim(),
        'fullName': '${firstNameController.text.trim()}',
        'mobile': '$countryCode${mobileController.text.trim()}',
        'countryCode': countryCode,
        'vehicleNumber': vehicleNumberController.text.trim().toUpperCase(),
        'vehicleBrand': vehicleBrandController.text.trim(),
        'vehicleModel': vehicleModelController.text.trim(),
        'engineTypes': selectedEngineTypes,
        'chassisNumber': chassisNumberController.text.trim().toUpperCase(),
        'insuranceLastRenewed': selectedInsuranceDate?.toIso8601String(),
        'insuranceReminderDate': insuranceReminderDate?.toIso8601String(),
        'serviceReminder': int.parse(serviceReminderController.text.trim()),
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'status': 'active',
      });

      final jobCardBox = await Hive.openBox('jobCards');
      await jobCardBox.put(jobCardId, {
        'jobCardId': jobCardId,
        'customerId': customerId,
        'customerName': '${firstNameController.text.trim()}',
        'mobile': '$countryCode${mobileController.text.trim()}',
        'vehicleNumber': vehicleNumberController.text.trim().toUpperCase(),
        'vehicleBrand': vehicleBrandController.text.trim(),
        'vehicleModel': vehicleModelController.text.trim(),
        'engineTypes': selectedEngineTypes,
        'chassisNumber': chassisNumberController.text.trim().toUpperCase(),
        'jobStatus': 'Open Job',
        'inDate': (selectedInDate ?? DateTime.now()).toIso8601String(),
        'odometerReading': int.parse(odometerController.text.trim()),
        'expectedOutDate': selectedExpectedOutDate?.toIso8601String(),
        'advancePayment': advancePayment,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'serviceDetails': '',
        'estimatedCost': 0,
        'actualCost': 0,
        'notes': '',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Customer & Job Card created successfully!',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pop(context, true);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _selectInsuranceDate() async {
    FocusScope.of(context).unfocus();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedInsuranceDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedInsuranceDate = pickedDate;
        insuranceReminderDate = DateTime(
          pickedDate.year + 1,
          pickedDate.month,
          pickedDate.day,
        );
        insuranceDateController.text =
            "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
      });
    }
  }

  Future<void> _selectInDate() async {
    FocusScope.of(context).unfocus();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedInDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedInDate = pickedDate;
        inDateController.text =
            "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
      });
    }
  }

  Future<void> _selectExpectedOutDate() async {
    FocusScope.of(context).unfocus();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedExpectedOutDate ?? (selectedInDate ?? DateTime.now()),
      firstDate: selectedInDate ?? DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedExpectedOutDate = pickedDate;
        expectedOutDateController.text =
            "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.image, color: Colors.blue),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bolt, color: Colors.blue),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'Add New Customer',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('First Name*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: firstNameController,
                      decoration: InputDecoration(
                        hintText: 'First Name',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Please enter first name' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Primary Mobile Number*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 100,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: countryCode,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(value: '+91', child: Text('+91')),
                                DropdownMenuItem(value: '+1', child: Text('+1')),
                                DropdownMenuItem(value: '+44', child: Text('+44')),
                                DropdownMenuItem(value: '+971', child: Text('+971')),
                              ],
                              onChanged: (value) => setState(() => countryCode = value!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: mobileController,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            decoration: InputDecoration(
                              hintText: 'Primary Mobile Number',
                              hintStyle: TextStyle(color: Colors.grey.shade400),
                              counterText: '',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Please enter mobile number';
                              if (value.length != 10) return 'Mobile number must be 10 digits';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Customer Address', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: customerAddressController,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: 'Enter customer address',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Vehicle Number*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: vehicleNumberController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'MH12AA1234',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Please enter vehicle number' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Vehicle Brand*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) return vehicleBrands;
                        return vehicleBrands.where((option) => option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
                      },
                      onSelected: (selection) => vehicleBrandController.text = selection,
                      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                        if (vehicleBrandController.text.isNotEmpty && controller.text.isEmpty) {
                          controller.text = vehicleBrandController.text;
                        }
                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            hintText: 'Select or type vehicle brand',
                            hintStyle: TextStyle(color: Colors.grey.shade400),
                            suffixIcon: const Icon(Icons.arrow_drop_down),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Please enter vehicle brand' : null,
                          onChanged: (value) => vehicleBrandController.text = value,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Vehicle Model*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        final models = vehicleModels[vehicleBrandController.text] ?? [];
                        if (textEditingValue.text.isEmpty) return models;
                        return models.where((option) => option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
                      },
                      onSelected: (selection) => vehicleModelController.text = selection,
                      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                        if (vehicleModelController.text.isNotEmpty && controller.text.isEmpty) {
                          controller.text = vehicleModelController.text;
                        }
                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            hintText: 'Select or type vehicle model',
                            hintStyle: TextStyle(color: Colors.grey.shade400),
                            suffixIcon: const Icon(Icons.arrow_drop_down),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Please enter vehicle model' : null,
                          onChanged: (value) => vehicleModelController.text = value,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Engine Type*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    InputDecorator(
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: ['Petrol','Diesel','CNG','Hybrid','LPG','EV'].map((type) {
                          final isSelected = selectedEngineTypes.contains(type);
                          return FilterChip(
                            label: Text(type),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  selectedEngineTypes.add(type);
                                } else {
                                  selectedEngineTypes.remove(type);
                                }
                              });
                            },
                            selectedColor: Colors.blue.shade100,
                            checkmarkColor: Colors.blue.shade800,
                            labelStyle: TextStyle(color: isSelected ? Colors.blue.shade800 : Colors.black87),
                            backgroundColor: Colors.grey.shade100,
                          );
                        }).toList(),
                      ),
                    ),
                    if (selectedEngineTypes.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 12),
                        child: Text('Please select at least one engine type', style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
                      ),
                    const SizedBox(height: 16),
                    const Text('Odometer Reading (KM)*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: odometerController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Enter odometer reading',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        prefixIcon: const Icon(Icons.speed, color: Colors.orange),
                        suffixText: 'KM',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter odometer reading';
                        if (int.tryParse(value) == null) return 'Please enter a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Fuel Capacity', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: fuelCapacityController.text.isEmpty ? null : fuelCapacityController.text,
                      decoration: InputDecoration(
                        hintText: 'Select Fuel Capacity',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                      items: List.generate(21, (index) => index * 5)
                          .map((percentage) => DropdownMenuItem<String>(
                                value: '$percentage%',
                                child: Text('$percentage%'),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          fuelCapacityController.text = value;
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Chassis Number', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: chassisNumberController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'Chassis Number',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Insurance Last Renewed Date*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _selectInsuranceDate,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: insuranceDateController,
                          decoration: InputDecoration(
                            hintText: 'Select insurance renewed date',
                            hintStyle: TextStyle(color: Colors.grey.shade400),
                            suffixIcon: const Icon(Icons.calendar_today),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Please select the insurance renewed date' : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (insuranceReminderDate != null)
                      Text(
                        "Next reminder: ${insuranceReminderDate!.day.toString().padLeft(2, '0')}-${insuranceReminderDate!.month.toString().padLeft(2, '0')}-${insuranceReminderDate!.year}",
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontStyle: FontStyle.italic),
                      ),
                    const SizedBox(height: 16),
                    const Text('Service Reminder In Days*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: serviceReminderController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Enter days (e.g., 30, 60, 90)',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter service reminder days';
                        if (int.tryParse(value) == null) return 'Please enter a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text('JOB CARD DETAILS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('In Date*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _selectInDate,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: inDateController,
                          decoration: InputDecoration(
                            hintText: 'Select vehicle in date',
                            hintStyle: TextStyle(color: Colors.grey.shade400),
                            suffixIcon: const Icon(Icons.calendar_today, color: Colors.blue),
                            prefixIcon: const Icon(Icons.login, color: Colors.green),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Please select in date' : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Expected Out Date*', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _selectExpectedOutDate,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: expectedOutDateController,
                          decoration: InputDecoration(
                            hintText: 'Select expected out date',
                            hintStyle: TextStyle(color: Colors.grey.shade400),
                            suffixIcon: const Icon(Icons.calendar_today, color: Colors.blue),
                            prefixIcon: const Icon(Icons.logout, color: Colors.red),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Please select expected out date' : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (selectedInDate != null && selectedExpectedOutDate != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Duration: ${selectedExpectedOutDate!.difference(selectedInDate!).inDays} days',
                                style: TextStyle(fontSize: 13, color: Colors.blue.shade700, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    const Text('Advance Payment', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: advancePaymentController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        hintText: 'Enter advance payment amount',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        prefixIcon: const Icon(Icons.currency_rupee, color: Colors.green),
                        suffixText: 'INR',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue, width: 2)),
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid amount';
                          }
                          if (double.parse(value) < 0) {
                            return 'Amount cannot be negative';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.green.shade700, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Optional: Record any advance payment received from customer',
                              style: TextStyle(fontSize: 12, color: Colors.green.shade700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.grey.shade300, blurRadius: 10, offset: const Offset(0, -2)),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveCustomerAndCreateJob,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isSaving ? Colors.grey : Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: _isSaving
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                          ),
                          SizedBox(width: 12),
                          Text('SAVING...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                        ],
                      )
                    : const Text('SUBMIT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    mobileController.dispose();
    vehicleNumberController.dispose();
    chassisNumberController.dispose();
    fuelCapacityController.dispose();
    customerAddressController.dispose();
    serviceReminderController.dispose();
    vehicleBrandController.dispose();
    vehicleModelController.dispose();
    insuranceDateController.dispose();
    inDateController.dispose();
    odometerController.dispose();
    expectedOutDateController.dispose();
    advancePaymentController.dispose();
    super.dispose();
  }
}