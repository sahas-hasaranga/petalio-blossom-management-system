import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class RecentHarvestsChart extends StatelessWidget {
  const RecentHarvestsChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Recent Harvests (Past 7 Days)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('harvests')
                    .where('timestamp',
                        isGreaterThanOrEqualTo:
                            DateTime.now().subtract(const Duration(days: 7)))
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('No harvest data in the last 7 days.',
                          style: TextStyle(color: Colors.grey)),
                    );
                  }

                  // Process data: aggregate by day
                  final Map<int, int> dailyTotals = {};
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);

                  // Initialize last 7 days with 0
                  for (int i = 6; i >= 0; i--) {
                    dailyTotals[i] = 0;
                  }

                  for (var doc in snapshot.data!.docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final timestamp = data['timestamp'] as Timestamp?;
                    final quantity = data['quantity'] as int? ?? 0;

                    if (timestamp != null) {
                      final date = timestamp.toDate();
                      final dayDate = DateTime(date.year, date.month, date.day);
                      final diffInDays = today.difference(dayDate).inDays;
                      
                      // diffInDays 0 = today, 1 = yesterday, etc.
                      if (diffInDays >= 0 && diffInDays <= 6) {
                        dailyTotals[diffInDays] =
                            (dailyTotals[diffInDays] ?? 0) + quantity;
                      }
                    }
                  }

                  final List<BarChartGroupData> barGroups = [];
                  for (int i = 6; i >= 0; i--) {
                    final xIndex = 6 - i; // 0 to 6 (left to right)
                    barGroups.add(
                      BarChartGroupData(
                        x: xIndex,
                        barRods: [
                          BarChartRodData(
                            toY: dailyTotals[i]!.toDouble(),
                            color: Theme.of(context).primaryColor,
                            width: 16,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4)),
                          ),
                        ],
                      ),
                    );
                  }

                  // Find max value to scale Y axis nicely
                  double maxY = 0;
                  for (var val in dailyTotals.values) {
                    if (val > maxY) maxY = val.toDouble();
                  }
                  if (maxY == 0) maxY = 10;
                  // Add 20% padding to top
                  maxY = maxY * 1.2;

                  return BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          tooltipPadding: const EdgeInsets.all(8),
                          tooltipMargin: 8,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${rod.toY.toInt()} stems',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final int daysAgo = 6 - value.toInt();
                              final date = today.subtract(Duration(days: daysAgo));
                              final text = DateFormat('E').format(date); // Mon, Tue
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  text,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            },
                            reservedSize: 30,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              if (value == 0 || value == maxY) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.right,
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: (maxY / 4).ceilToDouble() > 0 ? (maxY / 4).ceilToDouble() : 1,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey.withOpacity(0.2),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      borderData: FlBorderData(show: false),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
