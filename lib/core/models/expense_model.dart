import 'package:cloud_firestore/cloud_firestore.dart';

class Expense {
  final String id;
  final String userId;
  final double amount;
  final String categoryId;
  final String? paymentMethod;
  final String description;
  final String? receiptImageUrl;
  final DateTime date;
  final String? notes;

  Expense({
    required this.id,
    required this.userId,
    required this.amount,
    required this.categoryId,
    this.paymentMethod,
    required this.description,
    this.receiptImageUrl,
    required this.date,
    this.notes,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      categoryId: json['categoryId'] ?? '',
      paymentMethod: json['paymentMethod'],
      description: json['description'] ?? '',
      receiptImageUrl: json['receiptImageUrl'],
      date: (json['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'categoryId': categoryId,
      'paymentMethod': paymentMethod,
      'description': description,
      'receiptImageUrl': receiptImageUrl,
      'date': Timestamp.fromDate(date),
      'notes': notes,
    };
  }

  Expense copyWith({
    String? id,
    String? userId,
    double? amount,
    String? categoryId,
    String? paymentMethod,
    String? description,
    String? receiptImageUrl,
    DateTime? date,
    String? notes,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      receiptImageUrl: receiptImageUrl ?? this.receiptImageUrl,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }
  
  String get category {
    // This maps categoryId to a readable category name
    switch (categoryId) {
      case 'food_dining':
        return 'Food & Dining';
      case 'transportation':
        return 'Transportation';
      case 'shopping':
        return 'Shopping';
      case 'entertainment':
        return 'Entertainment';
      case 'utilities':
        return 'Utilities';
      case 'healthcare':
        return 'Healthcare';
      case 'education':
        return 'Education';
      case 'travel':
        return 'Travel';
      default:
        return categoryId;
    }
  }
}