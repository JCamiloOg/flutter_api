class CashRegisterSummary {
  final int id;
  final String name;

  const CashRegisterSummary({required this.id, required this.name});

  factory CashRegisterSummary.fromJson(Map<String, dynamic> json) {
    return CashRegisterSummary(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
    );
  }
}

class BillUserSummary {
  final String identityDocument;
  final String firstName;
  final String lastName;

  const BillUserSummary({
    required this.identityDocument,
    required this.firstName,
    required this.lastName,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory BillUserSummary.fromJson(Map<String, dynamic> json) {
    return BillUserSummary(
      identityDocument: json['identityDocument'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
    );
  }
}

class BillModel {
  final int id;
  final String concept;
  final double amount;
  final DateTime date;
  final String userId;
  final int cashRegisterId;
  final CashRegisterSummary? cashRegister;
  final BillUserSummary? user;

  const BillModel({
    required this.id,
    required this.concept,
    required this.amount,
    required this.date,
    required this.userId,
    required this.cashRegisterId,
    this.cashRegister,
    this.user,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '0') ?? 0.0;

    return BillModel(
      id: (json['id'] as num).toInt(),
      concept: json['concept'] as String? ?? '',
      amount: parsedAmount,
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      userId: json['userId']?.toString() ?? '',
      cashRegisterId: (json['cashRegisterId'] as num?)?.toInt() ?? 0,
      cashRegister: json['cashRegister'] is Map<String, dynamic>
          ? CashRegisterSummary.fromJson(
              json['cashRegister'] as Map<String, dynamic>,
            )
          : null,
      user: json['user'] is Map<String, dynamic>
          ? BillUserSummary.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }
}
