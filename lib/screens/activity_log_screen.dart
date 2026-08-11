import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = Provider.of<AuthProvider>(context).userModel?.role;
    if (role != 'Admin') {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(child: Text('You do not have permission to access Activity Logs.')),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('System Audit Logs'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Theme.of(context).primaryColor.withOpacity(0.9), const Color(0xFF81C784)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('activity_logs')
                .orderBy('timestamp', descending: true)
                .limit(100) // limit for performance
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text('No activity logs found.', style: TextStyle(color: Colors.white70, fontSize: 16)),
                );
              }

              final logs = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index].data() as Map<String, dynamic>;
                  final actionType = log['actionType'] ?? 'UNKNOWN';
                  final description = log['description'] ?? '';
                  final email = log['email'] ?? 'Unknown User';
                  final timestamp = log['timestamp'] as Timestamp?;
                  
                  final dateStr = timestamp != null 
                    ? DateFormat('MMM d, yyyy - hh:mm a').format(timestamp.toDate()) 
                    : 'Just now';

                  IconData actionIcon;
                  Color actionColor;

                  switch (actionType) {
                    case 'LOGIN':
                      actionIcon = Icons.login;
                      actionColor = Colors.blue;
                      break;
                    case 'CREATE_ORDER':
                      actionIcon = Icons.shopping_cart;
                      actionColor = Colors.orange;
                      break;
                    case 'GENERATE_SALARY':
                      actionIcon = Icons.request_quote;
                      actionColor = Colors.purple;
                      break;
                    default:
                      actionIcon = Icons.info;
                      actionColor = Colors.grey;
                  }

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: actionColor.withOpacity(0.1),
                            child: Icon(actionIcon, color: actionColor, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      actionType.replaceAll('_', ' '),
                                      style: TextStyle(fontWeight: FontWeight.bold, color: actionColor, fontSize: 13),
                                    ),
                                    Text(
                                      dateStr,
                                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  description,
                                  style: const TextStyle(fontSize: 15),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'By: $email',
                                  style: TextStyle(color: Colors.grey[700], fontSize: 13, fontStyle: FontStyle.italic),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
