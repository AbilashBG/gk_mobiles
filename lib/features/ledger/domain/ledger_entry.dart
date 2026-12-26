enum TransactionType { income, expense }

enum IncomeKind { product, service }

class LedgerEntry {
  const LedgerEntry({
    this.id,
    required this.type,
    this.incomeKind = IncomeKind.product,
    required this.itemName,
    required this.category,
    this.description = '',
    this.quantity = 1,
    this.unitCostCents = 0,
    this.unitPriceCents = 0,
    required this.amountCents,
    required this.paidCents,
    required this.paymentMethod,
    this.notes = '',
    required this.occurredAt,
  });

  final int? id;
  final TransactionType type;
  final IncomeKind incomeKind;
  final String itemName;
  final String category;
  final String description;
  final int quantity;
  final int unitCostCents;
  final int unitPriceCents;
  final int amountCents;
  final int paidCents;
  final String paymentMethod;
  final String notes;
  final DateTime occurredAt;

  int get grossProfitCents => type == TransactionType.income
      ? amountCents - unitCostCents * quantity
      : 0;

  int get pendingCents => amountCents - paidCents;

  Map<String, Object?> toMap() => {
    'type': type.name,
    'income_kind': incomeKind.name,
    'item_name': itemName,
    'category': category,
    'description': description,
    'quantity': quantity,
    'unit_cost_cents': unitCostCents,
    'unit_price_cents': unitPriceCents,
    'amount_cents': amountCents,
    'paid_cents': paidCents,
    'payment_method': paymentMethod,
    'notes': notes,
    'occurred_at': occurredAt.toIso8601String(),
  };

  factory LedgerEntry.fromMap(Map<String, Object?> map) => LedgerEntry(
    id: map['id'] as int,
    type: TransactionType.values.byName(map['type']! as String),
    incomeKind: IncomeKind.values.byName(map['income_kind']! as String),
    itemName: map['item_name']! as String,
    category: map['category']! as String,
    description: map['description']! as String,
    quantity: map['quantity']! as int,
    unitCostCents: map['unit_cost_cents']! as int,
    unitPriceCents: map['unit_price_cents']! as int,
    amountCents: map['amount_cents']! as int,
    paidCents: map['paid_cents']! as int,
    paymentMethod: map['payment_method']! as String,
    notes: map['notes']! as String,
    occurredAt: DateTime.parse(map['occurred_at']! as String),
  );
}
