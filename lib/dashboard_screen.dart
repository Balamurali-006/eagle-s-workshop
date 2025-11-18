// dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'inventory_screen.dart';
import 'job_card_status_screen.dart';
import 'quotation_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String selectedPeriod = '1M';
  DateTime? startDate;
  DateTime? endDate;
  bool isDarkMode = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // User profile data
  String userName = 'P.S.MOHAN';
  String businessName = "EAGLE'S Workshop";
  String phoneNumber = '+91 98656 79726';
  String email = 'eagleautocars79726@gmail. Com';

  @override
  void initState() {
    super.initState();
    _updateDateRange();
    _loadThemePreference();
    _loadUserProfile();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _saveThemePreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? 'P.S.MOHAN';
      businessName = prefs.getString('businessName') ?? "EAGLE'S Workshop";
      phoneNumber = prefs.getString('phoneNumber') ?? '+91 98656 79726';
      email = prefs.getString('email') ?? 'eagleautocars79726@gmail. Com';
    });
  }

  Future<void> _saveUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', userName);
    await prefs.setString('businessName', businessName);
    await prefs.setString('phoneNumber', phoneNumber);
    await prefs.setString('email', email);
  }

  void _updateDateRange() {
    final now = DateTime.now();
    switch (selectedPeriod) {
      case '1M':
        startDate = DateTime(now.year, now.month - 1, now.day);
        break;
      case '3M':
        startDate = DateTime(now.year, now.month - 3, now.day);
        break;
      case '6M':
        startDate = DateTime(now.year, now.month - 6, now.day);
        break;
      case '1Yr':
        startDate = DateTime(now.year - 1, now.month, now.day);
        break;
      case 'All':
        startDate = null;
        break;
    }
    endDate = now;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5);
    final cardColor = isDarkMode ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final subtextColor = isDarkMode ? Colors.grey[400] : Colors.grey[600];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: bgColor,
      drawer: _buildDrawer(cardColor, textColor, subtextColor),
      body: CustomScrollView(
        slivers: [
          // Enhanced App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: isDarkMode ? const Color(0xFF2C2C2C) : Colors.white,
            elevation: 8,
            shadowColor: Colors.black.withOpacity(0.3),
            leading: IconButton(
              icon: Icon(Icons.menu, color: isDarkMode ? Colors.white : Colors.black),
              onPressed: () {
                _scaffoldKey.currentState?.openDrawer();
              },
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.notifications_outlined,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
                onPressed: () {
                  // Show notifications
                },
              ),
              IconButton(
                icon: Icon(
                  isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  color: isDarkMode ? Colors.amber : Colors.indigo,
                ),
                onPressed: () {
                  setState(() {
                    isDarkMode = !isDarkMode;
                  });
                  _saveThemePreference(isDarkMode);
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDarkMode
                        ? [const Color(0xFF2C2C2C), const Color(0xFF3A3A3A)]
                        : [Colors.blue.shade50, Colors.white],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 50, 16, 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.blue, Colors.lightBlue],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.business,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      businessName,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.verified, color: Colors.blue, size: 20),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userName,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: subtextColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Period Filter Buttons
                Container(
                  color: isDarkMode ? const Color(0xFF2C2C2C) : Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildPeriodButton('1M', textColor, subtextColor),
                        const SizedBox(width: 8),
                        _buildPeriodButton('3M', textColor, subtextColor),
                        const SizedBox(width: 8),
                        _buildPeriodButton('6M', textColor, subtextColor),
                        const SizedBox(width: 8),
                        _buildPeriodButton('1Yr', textColor, subtextColor),
                        const SizedBox(width: 8),
                        _buildPeriodButton('All', textColor, subtextColor),
                        const SizedBox(width: 16),
                        Container(
                          decoration: BoxDecoration(
                            color: isDarkMode ? const Color(0xFF3A3A3A) : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: IconButton(
                            icon: Icon(Icons.calendar_today, size: 20, color: textColor),
                            onPressed: () async {
                              final DateTimeRange? picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                                initialDateRange: startDate != null && endDate != null
                                    ? DateTimeRange(start: startDate!, end: endDate!)
                                    : null,
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedPeriod = 'Custom';
                                  startDate = picked.start;
                                  endDate = picked.end;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Status Cards with Real-time Data (CLICKABLE)
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('jobCards').snapshots(),
                  builder: (context, snapshot) {
                    int openJobs = 0;
                    int readyJobs = 0;
                    int deliveredJobs = 0;

                    if (snapshot.hasData) {
                      for (var doc in snapshot.data!.docs) {
                        final data = doc.data() as Map<String, dynamic>;
                        final status = data['jobStatus'] ?? '';
                        
                        if (startDate != null && data['createdAt'] != null) {
                          final createdAt = (data['createdAt'] as Timestamp).toDate();
                          if (createdAt.isBefore(startDate!) || createdAt.isAfter(endDate!)) {
                            continue;
                          }
                        }
                        
                        if (status == 'Open Job') openJobs++;
                        if (status == 'Ready Job') readyJobs++;
                        if (status == 'Delivered') deliveredJobs++;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildClickableStatusCard(
                              'Open Job',
                              '$openJobs',
                              Colors.blue,
                              cardColor,
                              textColor,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const JobCardStatusScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildClickableStatusCard(
                              'Ready Job',
                              '$readyJobs',
                              Colors.orange,
                              cardColor,
                              textColor,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const JobCardStatusScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildClickableStatusCard(
                              'Delivered',
                              '$deliveredJobs',
                              Colors.green,
                              cardColor,
                              textColor,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const JobCardStatusScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Financial Cards with REAL DATA (CLICKABLE)
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('quotations').snapshots(),
                  builder: (context, snapshot) {
                    double sparePartSales = 0;
                    double serviceCharges = 0;

                    if (snapshot.hasData) {
                      for (var doc in snapshot.data!.docs) {
                        final data = doc.data() as Map<String, dynamic>;
                        
                        // Filter by date range
                        if (startDate != null && data['createdAt'] != null) {
                          final createdAt = (data['createdAt'] as Timestamp).toDate();
                          if (createdAt.isBefore(startDate!) || createdAt.isAfter(endDate!)) {
                            continue;
                          }
                        }
                        
                        // Use sparesTotal
                        if (data['sparesTotal'] != null) {
                          final total = data['sparesTotal'];
                          sparePartSales += (total is int) ? total.toDouble() : total;
                        }
                        
                        // Use servicesTotal
                        if (data['servicesTotal'] != null) {
                          final total = data['servicesTotal'];
                          serviceCharges += (total is int) ? total.toDouble() : total;
                        }
                      }
                    }

                    final totalCollection = sparePartSales + serviceCharges;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildClickableFinancialCard(
                              'Spare Part\nSales',
                              'Rs. ${sparePartSales.toStringAsFixed(0)}',
                              Icons.build_circle,
                              Colors.purple,
                              cardColor,
                              textColor,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const InventoryScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildClickableFinancialCard(
                              'Service\nCharges',
                              'Rs. ${serviceCharges.toStringAsFixed(0)}',
                              Icons.handyman,
                              Colors.teal,
                              cardColor,
                              textColor,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const InventoryScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildClickableFinancialCard(
                              'Total\nCollection',
                              'Rs. ${totalCollection.toStringAsFixed(0)}',
                              Icons.account_balance_wallet,
                              Colors.green,
                              cardColor,
                              textColor,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const InventoryScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Quick Actions Grid
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _buildActionCard(
                        'Job Cards',
                        Icons.assignment,
                        Colors.blue,
                        cardColor,
                        textColor,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const JobCardStatusScreen(),
                            ),
                          );
                        },
                      ),
                      _buildActionCard(
                        'Quotations',
                        Icons.receipt_long,
                        Colors.orange,
                        cardColor,
                        textColor,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const QuotationListScreen(),
                            ),
                          );
                        },
                      ),
                      _buildActionCard(
                        'Inventory',
                        Icons.inventory,
                        Colors.green,
                        cardColor,
                        textColor,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const InventoryScreen(),
                            ),
                          );
                        },
                      ),
                      _buildActionCard(
                        'Reports',
                        Icons.analytics,
                        Colors.purple,
                        cardColor,
                        textColor,
                        () {
                          _showFinancialReports(context, cardColor, textColor, subtextColor);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(Color cardColor, Color? textColor, Color? subtextColor) {
    return Drawer(
      backgroundColor: cardColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue.shade700, Colors.blue.shade400],
              ),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            accountName: Text(
              userName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            accountEmail: Text(email),
          ),
          ListTile(
            leading: Icon(Icons.person, color: textColor),
            title: Text('Edit Profile', style: TextStyle(color: textColor)),
            onTap: () {
              Navigator.pop(context);
              _showEditProfileDialog(cardColor, textColor);
            },
          ),
          ListTile(
            leading: Icon(Icons.settings, color: textColor),
            title: Text('Settings', style: TextStyle(color: textColor)),
            trailing: Switch(
              value: isDarkMode,
              onChanged: (value) {
                setState(() {
                  isDarkMode = value;
                });
                _saveThemePreference(value);
              },
              activeColor: Colors.blue,
            ),
            subtitle: Text(
              isDarkMode ? 'Dark Mode' : 'Light Mode',
              style: TextStyle(color: subtextColor, fontSize: 12),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.blue),
            title: Text('Dashboard', style: TextStyle(color: textColor)),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment, color: Colors.orange),
            title: Text('Job Cards', style: TextStyle(color: textColor)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const JobCardStatusScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long, color: Colors.purple),
            title: Text('Quotations', style: TextStyle(color: textColor)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const QuotationListScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory, color: Colors.green),
            title: Text('Inventory', style: TextStyle(color: textColor)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InventoryScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.help_outline, color: Colors.grey),
            title: Text('Help & Support', style: TextStyle(color: textColor)),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.grey),
            title: Text('About', style: TextStyle(color: textColor)),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(Color cardColor, Color? textColor) {
    final nameController = TextEditingController(text: userName);
    final businessController = TextEditingController(text: businessName);
    final phoneController = TextEditingController(text: phoneNumber);
    final emailController = TextEditingController(text: email);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.person, color: Colors.blue),
            const SizedBox(width: 8),
            Text('Edit Profile', style: TextStyle(color: textColor)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: businessController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Business Name',
                  labelStyle: TextStyle(color: textColor),
                  prefixIcon: const Icon(Icons.business, color: Colors.blue),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Owner Name',
                  labelStyle: TextStyle(color: textColor),
                  prefixIcon: const Icon(Icons.person, color: Colors.blue),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                style: TextStyle(color: textColor),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  labelStyle: TextStyle(color: textColor),
                  prefixIcon: const Icon(Icons.phone, color: Colors.blue),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                style: TextStyle(color: textColor),
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: TextStyle(color: textColor),
                  prefixIcon: const Icon(Icons.email, color: Colors.blue),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: textColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              setState(() {
                businessName = businessController.text;
                userName = nameController.text;
                phoneNumber = phoneController.text;
                email = emailController.text;
              });
              _saveUserProfile();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile updated successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: businessName,
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.blue, Colors.lightBlue],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.business, color: Colors.white, size: 32),
      ),
      children: [
        const Text('Auto Workshop Management System'),
        const SizedBox(height: 8),
        const Text('Manage your workshop efficiently with job cards, quotations, and inventory tracking.'),
      ],
    );
  }

  Widget _buildPeriodButton(String period, Color? textColor, Color? subtextColor) {
    final isSelected = selectedPeriod == period;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPeriod = period;
          _updateDateRange();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: [Colors.blue, Colors.lightBlue])
              : null,
          color: isSelected ? null : (isDarkMode ? const Color(0xFF3A3A3A) : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          period,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // CLICKABLE Status Card
  Widget _buildClickableStatusCard(
    String title,
    String value,
    Color color,
    Color cardColor,
    Color? textColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.work, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: textColor?.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CLICKABLE Financial Card
  Widget _buildClickableFinancialCard(
    String title,
    String value,
    IconData icon,
    Color color,
    Color cardColor,
    Color? textColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: textColor?.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    Color cardColor,
    Color? textColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFinancialReports(BuildContext context, Color cardColor, Color? textColor, Color? subtextColor) async {
    // Fetch data first
    final quotationsSnapshot = await FirebaseFirestore.instance.collection('quotations').get();
    
    double totalRevenue = 0;
    double totalSpares = 0;
    double totalServices = 0;
    int totalQuotations = 0;
    Map<String, double> sparePartsBreakdown = {};
    Map<String, double> servicesBreakdown = {};

    for (var doc in quotationsSnapshot.docs) {
      final data = doc.data();
      
      // Filter by date range
      if (startDate != null && data['createdAt'] != null) {
        final createdAt = (data['createdAt'] as Timestamp).toDate();
        if (createdAt.isBefore(startDate!) || createdAt.isAfter(endDate!)) {
          continue;
        }
      }
      
      totalQuotations++;
      
      // Calculate spare parts with breakdown from spareItems
      if (data['spareItems'] != null && data['spareItems'] is List) {
        for (var item in data['spareItems']) {
          final name = item['name'] ?? 'Unknown';
          final total = item['total'] ?? 0;
          final amount = (total is int) ? total.toDouble() : total;
          
          totalSpares += amount;
          sparePartsBreakdown[name] = (sparePartsBreakdown[name] ?? 0) + amount;
        }
      }
      // Use sparesTotal if spareItems not available
      else if (data['sparesTotal'] != null) {
        final total = data['sparesTotal'];
        final amount = (total is int) ? total.toDouble() : total;
        totalSpares += amount;
      }
      
      // Calculate services with breakdown from serviceItems
      if (data['serviceItems'] != null && data['serviceItems'] is List) {
        for (var item in data['serviceItems']) {
          final name = item['name'] ?? 'Unknown Service';
          final total = item['total'] ?? item['charge'] ?? 0;
          final amount = (total is int) ? total.toDouble() : total;
          
          totalServices += amount;
          servicesBreakdown[name] = (servicesBreakdown[name] ?? 0) + amount;
        }
      }
      // Use servicesTotal if serviceItems not available
      else if (data['servicesTotal'] != null) {
        final total = data['servicesTotal'];
        final amount = (total is int) ? total.toDouble() : total;
        totalServices += amount;
      }
    }

    totalRevenue = totalSpares + totalServices;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.analytics, color: Colors.blue),
            const SizedBox(width: 8),
            Text('Financial Reports', style: TextStyle(color: textColor)),
          ],
        ),
        content: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('quotations').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            // Recalculate for real-time updates in the dialog
            double liveRevenue = 0;
            double liveSpares = 0;
            double liveServices = 0;
            int liveQuotations = 0;
            Map<String, double> liveSparePartsBreakdown = {};
            Map<String, double> liveServicesBreakdown = {};

            for (var doc in snapshot.data!.docs) {
              final data = doc.data() as Map<String, dynamic>;
              
              // Filter by date range
              if (startDate != null && data['createdAt'] != null) {
                final createdAt = (data['createdAt'] as Timestamp).toDate();
                if (createdAt.isBefore(startDate!) || createdAt.isAfter(endDate!)) {
                  continue;
                }
              }
              
              liveQuotations++;
              
              // Calculate spare parts with breakdown from spareItems
              if (data['spareItems'] != null && data['spareItems'] is List) {
                for (var item in data['spareItems']) {
                  final name = item['name'] ?? 'Unknown';
                  final total = item['total'] ?? 0;
                  final amount = (total is int) ? total.toDouble() : total;
                  
                  liveSpares += amount;
                  liveSparePartsBreakdown[name] = (liveSparePartsBreakdown[name] ?? 0) + amount;
                }
              }
              // Use sparesTotal if spareItems not available
              else if (data['sparesTotal'] != null) {
                final total = data['sparesTotal'];
                final amount = (total is int) ? total.toDouble() : total;
                liveSpares += amount;
              }
              
              // Calculate services with breakdown from serviceItems
              if (data['serviceItems'] != null && data['serviceItems'] is List) {
                for (var item in data['serviceItems']) {
                  final name = item['name'] ?? 'Unknown Service';
                  final total = item['total'] ?? item['charge'] ?? 0;
                  final amount = (total is int) ? total.toDouble() : total;
                  
                  liveServices += amount;
                  liveServicesBreakdown[name] = (liveServicesBreakdown[name] ?? 0) + amount;
                }
              }
              // Use servicesTotal if serviceItems not available
              else if (data['servicesTotal'] != null) {
                final total = data['servicesTotal'];
                final amount = (total is int) ? total.toDouble() : total;
                liveServices += amount;
              }
            }

            liveRevenue = liveSpares + liveServices;

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Section
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade700, Colors.blue.shade400],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Revenue',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Rs.${liveRevenue.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Period: $selectedPeriod',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '$liveQuotations Quotations',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Spare Parts Section
                  Text(
                    'Spare Parts Sales',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.purple.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.build_circle, color: Colors.purple, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Rs.${liveSpares.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                          ],
                        ),
                        if (liveSparePartsBreakdown.isNotEmpty) ...[
                          const Divider(height: 16),
                          ...liveSparePartsBreakdown.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: subtextColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Rs.${entry.value.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Services Section
                  Text(
                    'Service Charges',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.teal.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.handyman, color: Colors.teal, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Rs.${liveServices.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                          ],
                        ),
                        if (liveServicesBreakdown.isNotEmpty) ...[
                          const Divider(height: 16),
                          ...liveServicesBreakdown.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: subtextColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Rs.${entry.value.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close', style: TextStyle(color: textColor)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              // Generate and print PDF report
              await _generateAndPrintReport(
                totalRevenue,
                totalSpares,
                totalServices,
                totalQuotations,
                sparePartsBreakdown,
                servicesBreakdown,
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('Export'),
          ),
        ],
      ),
    );
  }

  // Generate PDF Report and Print
  Future<void> _generateAndPrintReport(
    double totalRevenue,
    double totalSpares,
    double totalServices,
    int totalQuotations,
    Map<String, double> sparePartsBreakdown,
    Map<String, double> servicesBreakdown,
  ) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd MMM yyyy');
    final now = DateTime.now();

    // Determine period text
    String periodText = selectedPeriod;
    if (selectedPeriod == 'Custom' && startDate != null && endDate != null) {
      periodText = '${dateFormat.format(startDate!)} - ${dateFormat.format(endDate!)}';
    } else if (startDate != null && endDate != null) {
      periodText = '$selectedPeriod (${dateFormat.format(startDate!)} - ${dateFormat.format(endDate!)})';
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.blue, width: 2),
                ),
              ),
              padding: const pw.EdgeInsets.only(bottom: 16),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            businessName,
                            style: pw.TextStyle(
                              fontSize: 24,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue900,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            userName,
                            style: const pw.TextStyle(
                              fontSize: 12,
                              color: PdfColors.grey700,
                            ),
                          ),
                          pw.Text(
                            phoneNumber,
                            style: const pw.TextStyle(
                              fontSize: 12,
                              color: PdfColors.grey700,
                            ),
                          ),
                          pw.Text(
                            email,
                            style: const pw.TextStyle(
                              fontSize: 12,
                              color: PdfColors.grey700,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            'FINANCIAL REPORT',
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Generated: ${dateFormat.format(now)}',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey700,
                            ),
                          ),
                          pw.Text(
                            'Period: $periodText',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 24),

            // Summary Section
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Total Revenue',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Rs.${totalRevenue.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue900,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Total Quotations: $totalQuotations',
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 24),

            // Financial Breakdown
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Spare Parts Column
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.purple, width: 1),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'SPARE PARTS SALES',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.purple,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Divider(color: PdfColors.purple),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'Total',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              'Rs.${totalSpares.toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.purple,
                              ),
                            ),
                          ],
                        ),
                        if (sparePartsBreakdown.isNotEmpty) ...[
                          pw.SizedBox(height: 8),
                          pw.Divider(color: PdfColors.grey400),
                          ...sparePartsBreakdown.entries.map(
                            (entry) => pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(vertical: 4),
                              child: pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                children: [
                                  pw.Expanded(
                                    child: pw.Text(
                                      entry.key,
                                      style: const pw.TextStyle(
                                        fontSize: 10,
                                        color: PdfColors.grey700,
                                      ),
                                    ),
                                  ),
                                  pw.Text(
                                    'Rs.${entry.value.toStringAsFixed(2)}',
                                    style: const pw.TextStyle(
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                pw.SizedBox(width: 16),

                // Services Column
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.teal, width: 1),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'SERVICE CHARGES',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.teal,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Divider(color: PdfColors.teal),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'Total',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              'Rs.${totalServices.toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.teal,
                              ),
                            ),
                          ],
                        ),
                        if (servicesBreakdown.isNotEmpty) ...[
                          pw.SizedBox(height: 8),
                          pw.Divider(color: PdfColors.grey400),
                          ...servicesBreakdown.entries.map(
                            (entry) => pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(vertical: 4),
                              child: pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                children: [
                                  pw.Expanded(
                                    child: pw.Text(
                                      entry.key,
                                      style: const pw.TextStyle(
                                        fontSize: 10,
                                        color: PdfColors.grey700,
                                      ),
                                    ),
                                  ),
                                  pw.Text(
                                    'Rs.${entry.value.toStringAsFixed(2)}',
                                    style: const pw.TextStyle(
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 32),

            // Footer
            pw.Divider(color: PdfColors.grey400),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                'This is a computer-generated report',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                ),
              ),
            ),
          ];
        },
      ),
    );

    // Show print dialog
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Financial_Report_${dateFormat.format(now)}.pdf',
    );
  }
}