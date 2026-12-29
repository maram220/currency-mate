/// Exchange rates of one day. Every rate is the value of 1 euro.
class Rates {
  const Rates({required this.date, required this.perEuro, required this.names});

  final DateTime date;
  final Map<String, double> perEuro;

  /// Currency code to full name, such as `USD: United States Dollar`.
  final Map<String, String> names;

  factory Rates.fromJson(Map<String, dynamic> json) => Rates(
    date: DateTime.parse(json['date'] as String),
    perEuro: {
      'EUR': 1,
      for (final MapEntry(:key, :value) in (json['rates'] as Map).entries)
        key as String: (value as num).toDouble(),
    },
    names: (json['names'] as Map).cast<String, String>(),
  );

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'rates': perEuro,
    'names': names,
  };

  /// How much 1 [from] is worth in [to].
  double rate(String from, String to) => perEuro[to]! / perEuro[from]!;

  double convert(double amount, String from, String to) =>
      amount * rate(from, to);
}
