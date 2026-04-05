import 'package:cloud_firestore/cloud_firestore.dart';

class FoodItem {
  final String id;
  final String name;
  final DateTime expiryDate;
  final DateTime createdAt;
  final String status;
  final String source;
  final String? note;

  FoodItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.createdAt,
    this.status = 'pantry',
    this.source = 'manual',
    this.note,
  });

  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return expiry.difference(today).inDays;
  }

  bool get isExpired => daysLeft < 0;
  bool get isExpiringSoon => daysLeft >= 0 && daysLeft <= 2;

  factory FoodItem.fromMap(Map<String, dynamic> map, String documentId) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }
      if (value is DateTime) {
        return value;
      }
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return FoodItem(
      id: documentId,
      name: map['name'] ?? 'Unknown Item',
      expiryDate: parseDate(map['expiryDate']),
      createdAt: parseDate(map['createdAt']),
      status: map['status'] ?? 'pantry',
      source: map['source'] ?? 'manual',
      note: map['note'],
    );
  }

  FoodItem copyWith({
    String? id,
    String? name,
    DateTime? expiryDate,
    DateTime? createdAt,
    String? status,
    String? source,
    String? note,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      expiryDate: expiryDate ?? this.expiryDate,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      source: source ?? this.source,
      note: note ?? this.note,
    );
  }
}
