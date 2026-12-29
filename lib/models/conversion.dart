class Conversion {
  const Conversion({
    required this.amount,
    required this.from,
    required this.to,
    required this.result,
    required this.savedAt,
  });

  final double amount;
  final String from;
  final String to;
  final double result;
  final DateTime savedAt;

  factory Conversion.fromJson(Map<String, dynamic> json) => Conversion(
    amount: (json['amount'] as num).toDouble(),
    from: json['from'] as String,
    to: json['to'] as String,
    result: (json['result'] as num).toDouble(),
    savedAt: DateTime.parse(json['savedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'from': from,
    'to': to,
    'result': result,
    'savedAt': savedAt.toIso8601String(),
  };
}
