import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../widgets/paysheet_modal.dart';
import '../widgets/custom_app_drawer.dart';

class MyPaysheetsScreen extends StatelessWidget {
  const MyPaysheetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userModel = Provider.of<AuthProvider>(context).userModel;
    if (userModel == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Paysheets')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('My Paysheets'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const CustomAppDrawer(),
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
              const SizedBox(height: 16),
              const Icon(Icons.receipt_long, size: 64, color: Colors.white),
              const SizedBox(height: 8),
              const Text(
                'Digital Paysheets',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('salaries')
                      .where('uid', isEqualTo: userModel.uid)
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Error loading paysheets: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No paysheets generated yet.',
                          style: TextStyle(fontSize: 18, color: Colors.white70),
                        ),
                      );
                    }

                    final paysheets = snapshot.data!.docs;

                    return ListView.builder(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
                      itemCount: paysheets.length,
                      itemBuilder: (context, index) {
                        final data = paysheets[index].data() as Map<String, dynamic>;
                        
                        final month = data['month'] as int? ?? 1;
                        final year = data['year'] as int? ?? 2026;
                        final netTotal = (data['netTotal'] ?? 0.0) as double;
                        final monthDate = DateTime(year, month);
                        final displayMonth = DateFormat('MMMM yyyy').format(monthDate);

                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                              child: Icon(Icons.request_quote, color: Theme.of(context).primaryColor),
                            ),
                            title: Text(
                              displayMonth,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            subtitle: Text(
                              'Net Total: \$${netTotal.toStringAsFixed(2)}',
                              style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                            ),
                            trailing: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  PaysheetModal.show(
                                    context,
                                    name: data['name'] ?? 'Unknown',
                                    role: data['role'] ?? 'Worker',
                                    daysWorked: data['daysWorked'] ?? 0,
                                    basicPay: (data['basicPay'] ?? 0.0) as double,
                                    otHours: data['otHours'] ?? 0,
                                    otPay: (data['otPay'] ?? 0.0) as double,
                                    allowances: (data['allowances'] ?? 0.0) as double,
                                    deductions: (data['deductions'] ?? 0.0) as double,
                                    netTotal: netTotal,
                                    monthDate: monthDate,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('View', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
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
