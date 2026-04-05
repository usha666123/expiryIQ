import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../services/firestore_service.dart';

class ListPage extends StatelessWidget {
  const ListPage({super.key});

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0B1118) : const Color(0xFFF5F7FB);
    final cardBg = isDark ? const Color(0xFF121A24) : Colors.white;
    final muted = isDark ? Colors.white60 : const Color(0xFF5B6574);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Saved Items'),
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder<List<FoodItem>>(
        stream: FirestoreService.getItems(),
        builder: (context, snapshot) {
          final items = snapshot.data;

          if (items == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'No items saved yet.\nScan something to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: muted),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              final expiryDate = item.expiryDate;
              final daysLeft = item.daysLeft;
              final bool isExpired = daysLeft < 0;
              final bool isSoon = daysLeft >= 0 && daysLeft <= 7;
              final Color accent = isExpired
                  ? const Color(0xFFE85D75)
                  : isSoon
                      ? const Color(0xFFFFB84D)
                      : const Color(0xFF4CD7A1);
              final String status = isExpired
                  ? 'Expired'
                  : isSoon
                      ? 'Expiring Soon'
                      : 'Fresh';

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.10),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: isDark ? Colors.white10 : const Color(0xFFF0F3F8),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(Icons.inventory_2_outlined, color: accent),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : const Color(0xFF10223A),
                                  ),
                                ),
                              ),
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(99),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accent.withOpacity(0.45),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Expiry: ${_formatDate(expiryDate)}',
                            style: TextStyle(color: muted),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isExpired
                                ? 'Expired ${daysLeft.abs()} day${daysLeft.abs() == 1 ? '' : 's'} ago'
                                : daysLeft == 0
                                    ? 'Expires today'
                                    : '$daysLeft day${daysLeft == 1 ? '' : 's'} remaining',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withOpacity(0.06)
                                      : const Color(0xFFF3F6FB),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  item.source == 'scan' ? 'Scanned' : 'Manual',
                                  style: TextStyle(
                                    color: isDark ? Colors.white70 : const Color(0xFF607081),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => FirestoreService.deleteItem(item.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

