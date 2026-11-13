/// 인앱 별(재화) 구매 패키지 정의.
class StarPack {
  const StarPack({
    required this.id,
    required this.starAmount,
    required this.priceKrw,
    this.badge,
  });

  final String id;
  final int starAmount;
  final int priceKrw;
  final String? badge;

  int get pricePerStar => (priceKrw / starAmount).round();

  String get formattedPrice => _formatKrw(priceKrw);

  static String _formatKrw(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return '$amount원';
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '$buf원';
  }
}