class Expense {
  final String id;
  final String name;
  final double amount;
  final String category;
  final DateTime date;

  const Expense({
    required this.id,
    required this.name,
    required this.amount,
    required this.category,
    required this.date,
  });

  Expense copyWith({
    String? name,
    double? amount,
    String? category,
    DateTime? date,
  }) {
    return Expense(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }
}
