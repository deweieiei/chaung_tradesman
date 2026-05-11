class TicketTransaction {
  final int    id;
  final String type; // purchase_add / application_deduct / admin_adjust
  final int    amount;
  final int    balanceAfter;
  final String note;
  final String createdAt;

  TicketTransaction({
    required this.id, required this.type,
    required this.amount, required this.balanceAfter,
    required this.note, required this.createdAt,
  });

  factory TicketTransaction.fromJson(Map<String, dynamic> j) =>
    TicketTransaction(
      id:           j['id'],
      type:         j['type'] ?? '',
      amount:       j['amount'] ?? 0,
      balanceAfter: j['balanceAfter'] ?? 0,
      note:         j['note'] ?? '',
      createdAt:    j['createdAt'] ?? '',
    );
}

class TicketPackage {
  final int    id;
  final String name;
  final String description;
  final int    ticketCount;
  final double price;
  final int    validityDays;

  TicketPackage({
    required this.id, required this.name,
    required this.description, required this.ticketCount,
    required this.price, required this.validityDays,
  });

  factory TicketPackage.fromJson(Map<String, dynamic> j) => TicketPackage(
    id:           j['id'],
    name:         j['name'] ?? '',
    description:  j['description'] ?? '',
    ticketCount:  j['ticketCount'] ?? 0,
    price:        (j['price'] as num?)?.toDouble() ?? 0.0,
    validityDays: j['validityDays'] ?? 30,
  );
}

class TicketPayment {
  final int    id;
  final String packageName;
  final int    ticketCount;
  final double amount;
  final String paymentMethod;
  final String status;
  final String createdAt;

  TicketPayment({
    required this.id, required this.packageName,
    required this.ticketCount, required this.amount,
    required this.paymentMethod, required this.status,
    required this.createdAt,
  });

  factory TicketPayment.fromJson(Map<String, dynamic> j) => TicketPayment(
    id:            j['id'],
    packageName:   j['packageName'] ?? j['package']?['name'] ?? '',
    ticketCount:   j['ticketCount'] ?? 0,
    amount:        (j['amount'] as num?)?.toDouble() ?? 0.0,
    paymentMethod: j['paymentMethod'] ?? '',
    status:        j['status'] ?? '',
    createdAt:     j['createdAt'] ?? '',
  );
}
