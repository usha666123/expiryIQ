import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const Color primaryBlue = Color(0xFF2465E3);
  static const Color softBlue = Color(0xFF5B8DEF);
  static const Color lightBlue = Color(0xFFE5F0FF);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8FAFF);
  static const Color navyBlue = Color(0xFF1A3B5C);

  // 📊 Calculate stats
  Map<String, int> calculateStats(List<QueryDocumentSnapshot> docs) {
    int expired = 0;
    int nearExpiry = 0;
    int fresh = 0;

    for (var doc in docs) {
      DateTime date = (doc['expiryDate'] as Timestamp).toDate();
      int days = date.difference(DateTime.now()).inDays;

      if (days <= 0) {
        expired++;
      } else if (days <= 2) {
        nearExpiry++;
      } else {
        fresh++;
      }
    }

    return {
      "expired": expired,
      "near": nearExpiry,
      "fresh": fresh,
      "total": docs.length,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: offWhite,
      appBar: AppBar(
        title: const Text("Statistics"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('foods')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          final stats = calculateStats(docs);

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // 🔢 Total Items
                _buildBigCard(
                  title: "Total Items",
                  value: stats['total'].toString(),
                  color: primaryBlue,
                ),

                const SizedBox(height: 20),

                // 📊 Row Stats
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        "Expired",
                        stats['expired'].toString(),
                        Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        "Near Expiry",
                        stats['near'].toString(),
                        Colors.orange,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        "Fresh",
                        stats['fresh'].toString(),
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        "Safe %",
                        stats['total'] == 0
                            ? "0%"
                            : "${((stats['fresh']! / stats['total']!) * 100).toInt()}%",
                        primaryBlue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 📈 Progress Indicator
                _buildProgress(stats),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🔹 Big Card
  Widget _buildBigCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, softBlue],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 40,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // 🔹 Small Cards
  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: pureWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: navyBlue.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: navyBlue.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }

  // 🔹 Progress Bar
  Widget _buildProgress(Map<String, int> stats) {
    int total = stats['total']!;
    if (total == 0) return const SizedBox();

    double freshPercent = stats['fresh']! / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Fresh vs Expired",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: freshPercent,
            minHeight: 12,
            backgroundColor: Colors.red.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation(Colors.green),
          ),
        ),
      ],
    );
  }
}