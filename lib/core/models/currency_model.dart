class Currency {
  final String code;
  final String name;
  final String symbol;
  final bool isPopular;

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    this.isPopular = false,
  });

  // Predefined currencies
  static const usd = Currency(
    code: 'USD',
    name: 'US Dollar',
    symbol: '\$',
    isPopular: true,
  );

  static const eur = Currency(
    code: 'EUR',
    name: 'Euro',
    symbol: '€',
    isPopular: true,
  );

  static const gbp = Currency(
    code: 'GBP',
    name: 'British Pound',
    symbol: '£',
    isPopular: false,
  );

  static const inr = Currency(
    code: 'INR',
    name: 'Indian Rupee',
    symbol: '₹',
    isPopular: true,
  );

  static const jpy = Currency(
    code: 'JPY',
    name: 'Japanese Yen',
    symbol: '¥',
    isPopular: false,
  );

  static const aud = Currency(
    code: 'AUD',
    name: 'Australian Dollar',
    symbol: 'A\$',
    isPopular: false,
  );

  static const cad = Currency(
    code: 'CAD',
    name: 'Canadian Dollar',
    symbol: 'C\$',
    isPopular: false,
  );

  static const chf = Currency(
    code: 'CHF',
    name: 'Swiss Franc',
    symbol: 'CHF',
    isPopular: false,
  );

  static const cny = Currency(
    code: 'CNY',
    name: 'Chinese Yuan',
    symbol: '¥',
    isPopular: false,
  );

  // List of all supported currencies
  static const List<Currency> supportedCurrencies = [
    usd,
    eur,
    gbp,
    inr,
    jpy,
    aud,
    cad,
    chf,
    cny,
  ];

  // Popular currencies for quick access
  static const List<Currency> popularCurrencies = [
    usd,
    eur,
    inr,
  ];

  // Get currency by code
  static Currency? getByCode(String code) {
    try {
      return supportedCurrencies.firstWhere((currency) => currency.code == code);
    } catch (e) {
      return null;
    }
  }

  // Get default currency (Indian Rupee)
  static Currency get defaultCurrency => inr;

  // Check if currency code is supported
  static bool isSupported(String code) {
    return supportedCurrencies.any((currency) => currency.code == code);
  }

  // Factory method from JSON
  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      code: json['code'] as String? ?? 'INR',
      name: json['name'] as String? ?? 'Indian Rupee',
      symbol: json['symbol'] as String? ?? '₹',
      isPopular: json['isPopular'] as bool? ?? false,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'symbol': symbol,
      'isPopular': isPopular,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Currency && runtimeType == other.runtimeType && code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() {
    return 'Currency{code: $code, name: $name, symbol: $symbol}';
  }
}