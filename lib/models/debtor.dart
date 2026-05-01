class Debtor {
  final int id;
  final String name;
  final String? familyName;
  final String fullName;
  final double balance;
  final int? inactiveDays;
  final String? lastActivity;
  final List<Transaction>? transactions;
  final Map<String, dynamic>? totals;

  Debtor({
    required this.id,
    required this.name,
    this.familyName,
    required this.fullName,
    required this.balance,
    this.inactiveDays,
    this.lastActivity,
    this.transactions,
    this.totals,
  });

  factory Debtor.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('data') ? json['data'] : json;
    
    // API hujjatiga ko'ra balance ba'zan totals ichida, ba'zan data ichida keladi
    double balanceValue = 0;
    if (json.containsKey('totals') && json['totals'].containsKey('balance')) {
      balanceValue = (json['totals']['balance'] ?? 0).toDouble();
    } else {
      balanceValue = (data['total_debt'] ?? data['balance'] ?? 0).toDouble();
    }

    return Debtor(
      id: data['id'],
      name: data['name'],
      familyName: data['family_name'],
      fullName: data['full_name'] ?? "${data['name']} ${data['family_name'] ?? ''}".trim(),
      balance: balanceValue,
      inactiveDays: data['inactive_days'],
      lastActivity: data['last_activity'],
      transactions: data['transactions'] != null
          ? (data['transactions'] as List)
              .map((i) => Transaction.fromJson(i))
              .toList()
          : null,
      totals: json['totals'],
    );
  }
}

class Transaction {
  final int id;
  final double amount;
  final String type; // 'debt' or 'payment'
  final String? note;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    this.note,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      amount: (json['amount'] ?? 0).toDouble(),
      type: json['type'] ?? 'debt',
      note: json['note'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  bool get isDebt => type == 'debt';
}
