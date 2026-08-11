import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../core/utils/snackbar_utils.dart';
import '../core/services/activity_logger.dart';
import 'package:intl/intl.dart';

class SalaryManagementScreen extends StatefulWidget {
  const SalaryManagementScreen({super.key});

  @override
  State<SalaryManagementScreen> createState() => _SalaryManagementScreenState();
}

class _SalaryManagementScreenState extends State<SalaryManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Configuration for deterministic salary calculation
  Map<String, dynamic> _getSalaryConfig(String role) {
    if (role == 'Farm Manager') {
      return {
        'dailyBase': 100.0,
        'otRate': 20.0,
        'allowances': 250.0,
        'deductions': 50.0,
      };
    } else { // Worker
      return {
        'dailyBase': 50.0,
        'otRate': 10.0,
        'allowances': 100.0,
        'deductions': 20.0,
      };
    }
  }

  void _showGenerateSalaryForm(BuildContext context, Map<String, dynamic> user, int daysWorked) {
    final role = user['role'] ?? 'Worker';
    final name = user['name']?.isNotEmpty == true ? user['name'] : (user['email'] ?? 'Unknown');
    final uid = user['uid'];
    final config = _getSalaryConfig(role);
    
    // Calculate deterministic components
    final double basicPay = (config['dailyBase'] * daysWorked).toDouble();
    final int otHours = daysWorked * 2; // Simulated OT hours
    final double otPay = (otHours * config['otRate']).toDouble();
    
    // Input controllers for manual entry
    final TextEditingController allowancesController = TextEditingController(text: config['allowances'].toString());
    final TextEditingController deductionsController = TextEditingController(text: config['deductions'].toString());
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GENERATE SALARY',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              DateFormat('MMMM yyyy').format(DateTime.now()),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Employee Details
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor,
                            child: const Icon(Icons.person, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                Text(role, style: TextStyle(color: Colors.grey[700])),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Deterministic Earnings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Basic Pay ($daysWorked days)', style: TextStyle(color: Colors.grey[700], fontSize: 15)),
                          Text('\$${basicPay.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Overtime Pay ($otHours hrs)', style: TextStyle(color: Colors.grey[700], fontSize: 15)),
                          Text('\$${otPay.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(),
                    ),
                    const Text('Manual Adjustments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: allowancesController,
                      decoration: const InputDecoration(
                        labelText: 'Allowances (\$)',
                        prefixIcon: Icon(Icons.add_circle_outline, color: Colors.green),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: deductionsController,
                      decoration: const InputDecoration(
                        labelText: 'Deductions (\$)',
                        prefixIcon: Icon(Icons.remove_circle_outline, color: Colors.red),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 32),
                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                setModalState(() {
                                  isLoading = true;
                                });

                                final double customAllowances = double.tryParse(allowancesController.text) ?? 0.0;
                                final double customDeductions = double.tryParse(deductionsController.text) ?? 0.0;
                                final double netTotal = (basicPay + otPay + customAllowances) - customDeductions;

                                try {
                                  await FirebaseFirestore.instance.collection('salaries').add({
                                    'uid': uid,
                                    'name': name,
                                    'role': role,
                                    'daysWorked': daysWorked,
                                    'otHours': otHours,
                                    'basicPay': basicPay,
                                    'otPay': otPay,
                                    'allowances': customAllowances,
                                    'deductions': customDeductions,
                                    'netTotal': netTotal,
                                    'month': DateTime.now().month,
                                    'year': DateTime.now().year,
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });

                                  // Log Activity
                                  final currentUser = Provider.of<AuthProvider>(context, listen: false).userModel;
                                  if (currentUser != null) {
                                    ActivityLogger.logAction(
                                      uid: currentUser.uid,
                                      email: currentUser.email ?? 'Unknown',
                                      role: currentUser.role,
                                      actionType: 'GENERATE_SALARY',
                                      description: 'Generated salary for $name (UID: $uid)',
                                    );
                                  }

                                  if (context.mounted) {
                                    Navigator.pop(ctx);
                                    SnackBarUtils.showSuccess(context, 'Salary generated and saved successfully.');
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    SnackBarUtils.showError(context, 'Failed to save salary: $e');
                                  }
                                } finally {
                                  setModalState(() {
                                    isLoading = false;
                                  });
                                }
                              },
                              icon: const Icon(Icons.save, color: Colors.white),
                              label: const Text('Generate & Save Salary', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    final role = Provider.of<AuthProvider>(context).userModel?.role;
    if (role != 'Admin' && role != 'Farm Manager') {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(child: Text('You do not have permission to access Salary Management.')),
      );
    }

    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Salary Management'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Theme.of(context).primaryColor.withOpacity(0.8), const Color(0xFFA5D6A7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.date_range, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Period: ${DateFormat('MMMM yyyy').format(now)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection('users')
                      .where('role', whereIn: ['Worker', 'Farm Manager'])
                      .snapshots(),
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }

                    if (userSnapshot.hasError) {
                      return Center(child: Text('Error: ${userSnapshot.error}', style: const TextStyle(color: Colors.white)));
                    }

                    if (!userSnapshot.hasData || userSnapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No active employees found.',
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                      );
                    }

                    final employees = userSnapshot.data!.docs;

                    return ListView.builder(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
                      itemCount: employees.length,
                      itemBuilder: (context, index) {
                        final employeeData = employees[index].data() as Map<String, dynamic>;
                        final uid = employeeData['uid'] as String?;
                        final name = employeeData['name']?.isNotEmpty == true ? employeeData['name'] : (employeeData['email'] ?? 'Unknown');
                        final role = employeeData['role'] ?? 'Worker';

                        if (uid == null) return const SizedBox.shrink();

                        return FutureBuilder<QuerySnapshot>(
                          // Future builder querying attendance for the current month
                          future: _firestore
                              .collection('attendance')
                              .where('uid', isEqualTo: uid)
                              .where('timestamp', isGreaterThanOrEqualTo: firstDayOfMonth)
                              .get(),
                          builder: (context, attendanceSnapshot) {
                            int daysWorked = 0;
                            if (attendanceSnapshot.hasData) {
                              daysWorked = attendanceSnapshot.data!.docs.length;
                            }

                            final isManager = role == 'Farm Manager';
                            final roleColor = isManager ? Colors.blue[700]! : const Color(0xFF2E7D32);

                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: roleColor.withOpacity(0.1),
                                      child: Icon(isManager ? Icons.agriculture : Icons.handyman, color: roleColor),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                          Text(role, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Icon(Icons.event_available, size: 16, color: Theme.of(context).primaryColor),
                                              const SizedBox(width: 4),
                                              Text(
                                                '$daysWorked Days Worked',
                                                style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => _showGenerateSalaryForm(context, employeeData, daysWorked),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context).primaryColor,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: const Text('Generate Salary', style: TextStyle(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
