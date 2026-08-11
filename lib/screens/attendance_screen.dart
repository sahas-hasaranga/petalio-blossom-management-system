import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_app_drawer.dart';
import '../core/utils/snackbar_utils.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  String _getTodayString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _checkIn(String uid, String name, String role) async {
    setState(() => _isLoading = true);
    try {
      final todayStr = _getTodayString();
      final now = DateTime.now();
      
      await _firestore.collection('attendance').add({
        'uid': uid,
        'name': name,
        'role': role,
        'date': todayStr,
        'checkIn': Timestamp.fromDate(now),
        'checkOut': null,
        'hoursWorked': 0.0,
        'otHours': 0.0,
        // Backward compatibility for existing logic
        'timestamp': Timestamp.fromDate(now),
      });

      if (mounted) SnackBarUtils.showSuccess(context, 'Checked In successfully!');
    } catch (e) {
      if (mounted) SnackBarUtils.showError(context, 'Failed to check in: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _checkOut(String docId, Timestamp checkIn) async {
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final checkInTime = checkIn.toDate();
      final difference = now.difference(checkInTime);
      final double hoursWorked = difference.inMinutes / 60.0;
      final double otHours = hoursWorked > 8.0 ? hoursWorked - 8.0 : 0.0;

      await _firestore.collection('attendance').doc(docId).update({
        'checkOut': Timestamp.fromDate(now),
        'hoursWorked': hoursWorked,
        'otHours': otHours,
      });

      if (mounted) SnackBarUtils.showSuccess(context, 'Checked Out successfully!');
    } catch (e) {
      if (mounted) SnackBarUtils.showError(context, 'Failed to check out: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildCheckInCard(Map<String, dynamic>? todayRecord, String docId, String uid, String name, String role) {
    if (todayRecord == null) {
      // Not checked in yet
      return _buildActionCard(
        title: 'Check-In',
        subtitle: 'Start your shift for today',
        icon: Icons.login,
        color: Colors.green,
        onTap: () => _checkIn(uid, name, role),
      );
    } else if (todayRecord['checkOut'] == null) {
      // Checked in, but not checked out
      final checkInTime = (todayRecord['checkIn'] as Timestamp).toDate();
      final formattedTime = DateFormat('hh:mm a').format(checkInTime);
      return _buildActionCard(
        title: 'Check-Out',
        subtitle: 'Checked in at $formattedTime\nEnd your shift now',
        icon: Icons.logout,
        color: Colors.orange,
        onTap: () => _checkOut(docId, todayRecord['checkIn'] as Timestamp),
      );
    } else {
      // Checked out
      final checkOutTime = (todayRecord['checkOut'] as Timestamp).toDate();
      final formattedTime = DateFormat('hh:mm a').format(checkOutTime);
      final hours = (todayRecord['hoursWorked'] ?? 0.0) as double;
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text('Shift Completed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Checked out at $formattedTime', style: TextStyle(color: Colors.grey[700])),
              Text('Total Hours: ${hours.toStringAsFixed(1)} hrs', style: TextStyle(color: Colors.grey[700])),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: _isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(icon, color: color, size: 64),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.9), color],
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
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(title, style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamLogs(String currentRole) {
    if (currentRole != 'Admin' && currentRole != 'Farm Manager') {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Text('Team Logs (Today)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('attendance')
                .where('date', isEqualTo: _getTodayString())
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No team attendance recorded today.', style: TextStyle(color: Colors.white70)));
              }

              final logs = snapshot.data!.docs;

              return ListView.builder(
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final data = logs[index].data() as Map<String, dynamic>;
                  final name = data['name'] ?? 'Unknown';
                  final role = data['role'] ?? 'Worker';
                  
                  final checkInTime = data['checkIn'] != null ? DateFormat('hh:mm a').format((data['checkIn'] as Timestamp).toDate()) : 'N/A';
                  final checkOutTime = data['checkOut'] != null ? DateFormat('hh:mm a').format((data['checkOut'] as Timestamp).toDate()) : 'Active';
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                        child: Icon(Icons.person, color: Theme.of(context).primaryColor),
                      ),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('$role | In: $checkInTime | Out: $checkOutTime'),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userModel = Provider.of<AuthProvider>(context).userModel;
    if (userModel == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Attendance')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final uid = userModel.uid;
    final name = userModel.name?.isNotEmpty == true ? userModel.name! : (userModel.email ?? 'Unknown');
    final role = userModel.role;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Attendance'),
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
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                const Icon(Icons.access_time, size: 64, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  DateFormat('EEEE, MMMM d').format(DateTime.now()),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                
                // Real-time listener for current user's attendance today
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection('attendance')
                      .where('uid', isEqualTo: uid)
                      .where('date', isEqualTo: _getTodayString())
                      .limit(1)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
                    }

                    Map<String, dynamic>? todayRecord;
                    String docId = '';
                    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                      todayRecord = snapshot.data!.docs.first.data() as Map<String, dynamic>;
                      docId = snapshot.data!.docs.first.id;
                    }

                    return _buildCheckInCard(todayRecord, docId, uid, name, role);
                  },
                ),

                // Team logs for Admin/Manager
                if (role == 'Admin' || role == 'Farm Manager') Expanded(child: _buildTeamLogs(role)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
