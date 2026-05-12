enum PaymentMethod {
  cash,
  wallet,
  bank,
  debt;

  String get labelAr {
    return switch (this) {
      PaymentMethod.cash => 'نقدي',
      PaymentMethod.wallet => 'محفظة',
      PaymentMethod.bank => 'بنكي',
      PaymentMethod.debt => 'آجل',
    };
  }

  String get rpcValue => name;
}
