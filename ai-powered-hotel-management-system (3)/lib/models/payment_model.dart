import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String id;
  final String bookingId;
  final String userId;
  final double amount;
  final String method; // 'Credit Card' | 'Cash' | 'Bank Transfer'
  final String status; // 'Paid' | 'Failed' | 'Refunded'
  final DateTime timestamp;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.amount,
    required this.method,
    required this.status,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      'amount': amount,
      'method': method,
      'status': status,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map, String id) {
    return PaymentModel(
      id: id,
      bookingId: map['bookingId'] ?? '',
      userId: map['userId'] ?? '',
      amount: (map['amount'] is num) ? (map['amount'] as num).toDouble() : 0.0,
      method: map['method'] ?? 'Credit Card',
      status: map['status'] ?? 'Paid',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }
}
