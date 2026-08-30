enum TransactionType { print, gcash, gastos }
enum PrintType { print, xerox, both }
enum GcashType { cashIn, cashOut }
enum PaymentStatus { paid, unpaid, unclaimed }

class TransactionModel {
  final int? id;
  final TransactionType type;
  final String? customerName;
  final double total;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? editedAt;
  final DateTime? claimedAt;
  final PaymentStatus status;
  final PrintType? printType;
  final GcashType? gcashType;
  final double? charge;
  final String? description;

  TransactionModel({
    this.id,
    required this.type,
    this.customerName,
    required this.total,
    required this.createdAt,
    this.paidAt,
    this.editedAt,
    this.claimedAt,
    this.status = PaymentStatus.paid,
    this.printType,
    this.gcashType,
    this.charge,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'customer_name': customerName,
      'total': total,
      'created_at': createdAt.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'edited_at': editedAt?.toIso8601String(),
      'claimed_at': claimedAt?.toIso8601String(),
      'status': status.index,
      'print_type': printType?.index,
      'gcash_type': gcashType?.index,
      'charge': charge,
      'description': description,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      type: TransactionType.values[map['type']],
      customerName: map['customer_name'],
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at']),
      paidAt: map['paid_at'] != null ? DateTime.parse(map['paid_at']) : null,
      editedAt: map['edited_at'] != null ? DateTime.parse(map['edited_at']) : null,
      claimedAt: map['claimed_at'] != null ? DateTime.parse(map['claimed_at']) : null,
      status: PaymentStatus.values[map['status']],
      printType: map['print_type'] != null ? PrintType.values[map['print_type']] : null,
      gcashType: map['gcash_type'] != null ? GcashType.values[map['gcash_type']] : null,
      charge: map['charge'] != null ? (map['charge'] as num).toDouble() : null,
      description: map['description'],
    );
  }

  TransactionModel copyWith({
    int? id,
    TransactionType? type,
    String? customerName,
    double? total,
    DateTime? createdAt,
    DateTime? paidAt,
    DateTime? editedAt,
    DateTime? claimedAt,
    PaymentStatus? status,
    PrintType? printType,
    GcashType? gcashType,
    double? charge,
    String? description,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      customerName: customerName ?? this.customerName,
      total: total ?? this.total,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      editedAt: editedAt ?? this.editedAt,
      claimedAt: claimedAt ?? this.claimedAt,
      status: status ?? this.status,
      printType: printType ?? this.printType,
      gcashType: gcashType ?? this.gcashType,
      charge: charge ?? this.charge,
      description: description ?? this.description,
    );
  }
}