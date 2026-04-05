import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../services/firestore_service.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  int _daysUntil(DateTime date) {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return normalizedDate.difference(normalizedToday).inDays;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Pantry Insights'),
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder<List<FoodItem>>(
        stream: FirestoreService.getItems(),
        builder: (context, snapshot) {
          final parsedItems = List<FoodItem>.from(snapshot.data ?? const <FoodItem>[])
            ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

          int fresh = 0;
          int warning = 0;
          int expired = 0;
          int scanned = 0;
          int manual = 0;
          int totalPositiveDays = 0;
          int positiveDayItems = 0;

          for (final item in parsedItems) {
            if (item.source == 'scan') {
              scanned++;
            } else {
              manual++;
            }

            if (item.daysLeft < 0) {
              expired++;
            } else if (item.daysLeft <= 7) {
              warning++;
              totalPositiveDays += item.daysLeft;
              positiveDayItems++;
            } else {
              fresh++;
              totalPositiveDays += item.daysLeft;
              positiveDayItems++;
            }
          }

          final total = parsedItems.isEmpty ? 1 : parsedItems.length;
          final averageDaysLeft =
              positiveDayItems == 0 ? 0 : (totalPositiveDays / positiveDayItems).round();
          final healthScore = parsedItems.isEmpty
              ? 100
              : (((fresh * 1.0) + (warning * 0.5)) / parsedItems.length * 100).round();
          final urgentItems = parsedItems.where((item) => item.daysLeft <= 7).take(5).toList();
          final nextExpiry = parsedItems.isEmpty ? null : parsedItems.first;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0E2238),
                      Color(0xFF18476A),
                      Color(0xFF1F6B67),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pantry Health Score',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$healthScore%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      parsedItems.isEmpty
                          ? 'Your pantry is empty, so there is nothing at risk yet.'
                          : '$warning item${warning == 1 ? '' : 's'} need attention soon and $expired item${expired == 1 ? '' : 's'} are already overdue.',
                      style: const TextStyle(color: Colors.white70, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (!FirestoreService.firestoreAvailable &&
                  FirestoreService.lastError != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFFFD18B)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off, color: Color(0xFFB36A00)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          FirestoreService.lastError!,
                          style: const TextStyle(
                            color: Color(0xFF7A5719),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  _metricCard(
                    title: 'Total Items',
                    value: '${parsedItems.length}',
                    subtitle: 'Tracked foods',
                    color: const Color(0xFF123255),
                  ),
                  const SizedBox(width: 12),
                  _metricCard(
                    title: 'Avg Days Left',
                    value: '$averageDaysLeft',
                    subtitle: 'Across active items',
                    color: const Color(0xFF1E8E73),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _metricCard(
                    title: 'Scanned',
                    value: '$scanned',
                    subtitle: 'Added by label scan',
                    color: const Color(0xFF4A78F0),
                  ),
                  const SizedBox(width: 12),
                  _metricCard(
                    title: 'Manual',
                    value: '$manual',
                    subtitle: 'Added manually',
                    color: const Color(0xFF0F9D86),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expiry Breakdown',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 250,
                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 56,
                          sectionsSpace: 4,
                          sections: [
                            PieChartSectionData(
                              value: fresh.toDouble(),
                              title: '$fresh',
                              color: const Color(0xFF49C38B),
                              radius: 80,
                            ),
                            PieChartSectionData(
                              value: warning.toDouble(),
                              title: '$warning',
                              color: const Color(0xFFFFB84D),
                              radius: 80,
                            ),
                            PieChartSectionData(
                              value: expired.toDouble(),
                              title: '$expired',
                              color: const Color(0xFFE85D75),
                              radius: 80,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _legend('Fresh', fresh, const Color(0xFF49C38B), total),
                    const SizedBox(height: 10),
                    _legend('Expiring Soon', warning, const Color(0xFFFFB84D), total),
                    const SizedBox(height: 10),
                    _legend('Expired', expired, const Color(0xFFE85D75), total),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Next Expiry',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    if (nextExpiry == null)
                      const Text(
                        'No food items tracked yet.',
                        style: TextStyle(color: Color(0xFF607081)),
                      )
                    else
                      _insightRow(
                        title: nextExpiry.name,
                        subtitle:
                            'Expires on ${_formatDate(nextExpiry.expiryDate)} - Added by ${nextExpiry.source}',
                        trailing: nextExpiry.daysLeft < 0
                            ? 'Expired'
                            : nextExpiry.daysLeft == 0
                                ? 'Today'
                                : '${nextExpiry.daysLeft} day${nextExpiry.daysLeft == 1 ? '' : 's'}',
                        color: nextExpiry.daysLeft < 0
                            ? const Color(0xFFE85D75)
                            : nextExpiry.daysLeft <= 7
                                ? const Color(0xFFFFB84D)
                                : const Color(0xFF49C38B),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Urgent Action List',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    if (urgentItems.isEmpty)
                      const Text(
                        'No urgent items right now. Your pantry is in good shape.',
                        style: TextStyle(color: Color(0xFF607081)),
                      )
                    else
                      ...urgentItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _insightRow(
                            title: item.name,
                            subtitle:
                                'Expiry ${_formatDate(item.expiryDate)} - Source: ${item.source}',
                            trailing: item.daysLeft < 0
                                ? 'Expired'
                                : item.daysLeft == 0
                                    ? 'Today'
                                    : '${item.daysLeft}d',
                            color: item.daysLeft < 0
                                ? const Color(0xFFE85D75)
                                : const Color(0xFFFFB84D),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF607081)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(String title, int count, Color color, int total) {
    final percent = ((count / total) * 100).round();
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '$title - $count item${count == 1 ? '' : 's'}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          '$percent%',
          style: const TextStyle(color: Color(0xFF5B6574)),
        ),
      ],
    );
  }

  Widget _insightRow({
    required String title,
    required String subtitle,
    required String trailing,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.inventory_2_outlined, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF607081)),
              ),
            ],
          ),
        ),
        Text(
          trailing,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
