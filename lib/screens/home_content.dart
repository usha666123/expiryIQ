import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../services/firestore_service.dart';
import 'manual_add_page.dart';
import 'recipies_page.dart';

class HomeContent extends StatelessWidget {
  final VoidCallback? onOpenScan;

  const HomeContent({super.key, this.onOpenScan});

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0B1118) : const Color(0xFFF3F6FB);
    final headingColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: StreamBuilder<List<FoodItem>>(
          stream: FirestoreService.getItems(),
          builder: (context, snapshot) {
            final items = snapshot.data ?? [];
            int expired = 0;
            int soon = 0;
            int fresh = 0;

            for (final item in items) {
              if (item.daysLeft < 0) {
                expired++;
              } else if (item.daysLeft <= 7) {
                soon++;
              } else {
                fresh++;
              }
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0B1623),
                        Color(0xFF14324B),
                        Color(0xFF1D5B63),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF14324B).withOpacity(0.26),
                        blurRadius: 28,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ExpiryIQ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Stay ahead of food expiry with quick scans, manual tracking, and clear pantry status.',
                        style: TextStyle(color: Colors.white70, height: 1.4),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: _heroButton(
                              icon: Icons.document_scanner_outlined,
                              label: 'Open Scanner',
                              onTap: onOpenScan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _heroButton(
                              icon: Icons.edit_note,
                              label: 'Add Manual',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ManualAddPage(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _metricCard(
                      title: 'Fresh',
                      value: '$fresh',
                      color: const Color(0xFF49C38B),
                      icon: Icons.eco_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 12),
                    _metricCard(
                      title: 'Expiring Soon',
                      value: '$soon',
                      color: const Color(0xFFFFB84D),
                      icon: Icons.schedule_outlined,
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _wideStatusCard(
                  expired: expired,
                  total: items.length,
                  isDark: isDark,
                ),
                const SizedBox(height: 22),
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onOpenScan,
                        borderRadius: BorderRadius.circular(24),
                        child: _actionTile(
                          icon: Icons.camera_alt_outlined,
                          title: 'Scan label',
                          subtitle: 'Extract expiry from a food package',
                          isDark: isDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ManualAddPage(),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: _actionTile(
                          icon: Icons.playlist_add_circle_outlined,
                          title: 'Manual entry',
                          subtitle: 'Track anything without scanning',
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RecipesPage(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: _actionTile(
                    icon: Icons.restaurant_menu_outlined,
                    title: 'Recipe helper',
                    subtitle: 'Find ideas based on ingredients you already have',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Upcoming Expiry',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  _emptyCard(isDark: isDark)
                else
                  ...items.take(4).map((item) {
                    return _itemPreviewCard(
                      name: item.name,
                      date: _formatDate(item.expiryDate),
                      daysLeft: item.daysLeft,
                      source: item.source,
                      isDark: isDark,
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _heroButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF121A24) : Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 18),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : null,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wideStatusCard({
    required int expired,
    required int total,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2417) : const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF7B5D2D) : const Color(0xFFFFD18B),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB84D).withOpacity(0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.tips_and_updates_outlined, color: Color(0xFFB36A00)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              total == 0
                  ? 'Your pantry is empty right now. Add your first food item to start tracking.'
                  : '$expired item${expired == 1 ? '' : 's'} already expired. Review the pantry list and clear old stock.',
              style: TextStyle(
                color: isDark ? const Color(0xFFFFD18B) : const Color(0xFF7A5719),
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121A24) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF123255).withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF123255)),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF607081),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard({required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121A24) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        'No tracked food yet. Start with a scan or add one manually.',
        style: TextStyle(
          color: isDark ? Colors.white60 : const Color(0xFF607081),
          height: 1.35,
        ),
      ),
    );
  }

  Widget _itemPreviewCard({
    required String name,
    required String date,
    required int daysLeft,
    required String source,
    required bool isDark,
  }) {
    final Color accent = daysLeft < 0
        ? const Color(0xFFE85D75)
        : daysLeft <= 7
            ? const Color(0xFFFFB84D)
            : const Color(0xFF49C38B);
    final String status = daysLeft < 0
        ? 'Expired'
        : daysLeft == 0
            ? 'Today'
            : '$daysLeft day${daysLeft == 1 ? '' : 's'} left';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121A24) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.inventory_2_outlined, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Expiry $date - Added by $source',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF607081),
                  ),
                ),
              ],
            ),
          ),
          Text(
            status,
            style: TextStyle(color: accent, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
