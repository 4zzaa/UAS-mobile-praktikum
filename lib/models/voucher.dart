class Voucher {
  const Voucher({
    required this.code,
    required this.title,
    required this.discountText,
    required this.minPurchase,
    this.isClaimed = false,
  });

  final String code;
  final String title;
  final String discountText;
  final double minPurchase;
  final bool isClaimed;

  Voucher copyWith({bool? isClaimed}) => Voucher(
        code: code,
        title: title,
        discountText: discountText,
        minPurchase: minPurchase,
        isClaimed: isClaimed ?? this.isClaimed,
      );
}
