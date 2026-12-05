import 'qr_verify_response.dart' show GiftProduct;

int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

Map<String, dynamic>? _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

/// GET /badges cevabı.
class BadgesResponse {
  final int total;
  final int earnedCount;
  final List<BadgeItem> badges;

  BadgesResponse({
    required this.total,
    required this.earnedCount,
    required this.badges,
  });

  List<BadgeItem> get earned => badges.where((b) => b.earned).toList();
  List<BadgeItem> get locked => badges.where((b) => !b.earned).toList();

  /// Rozetlerden kazanılan toplam DryPara.
  int get totalRewardPaid => badges.fold<int>(0, (s, b) => s + b.rewardPaid);

  factory BadgesResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['badges'] is List)
        ? (json['badges'] as List)
              .map(_map)
              .whereType<Map<String, dynamic>>()
              .map(BadgeItem.fromJson)
              .toList()
        : <BadgeItem>[];
    return BadgesResponse(
      total: json['total'] != null ? _int(json['total']) : list.length,
      earnedCount: json['earned_count'] != null
          ? _int(json['earned_count'])
          : list.where((b) => b.earned).length,
      badges: list,
    );
  }
}

class BadgeItem {
  final int id;
  final String code;
  final String name;
  final String description;

  /// Yüklenmiş özel görsel (varsa tercih edilir).
  final String? image;
  final String icon;

  /// SVG rozet görseli (renkli).
  final String? iconUrl;

  /// SVG rozet görseli (gri, kilitli hali).
  final String? iconUrlLocked;
  final String? color;
  final int rewardTokens;
  final GiftProduct? gift;
  final bool earned;
  final String? earnedAt;
  final int rewardPaid;
  final BadgeProgress? progress;

  /// Kazanma kuralı. Eski cevaplarda bulunmayabilir.
  final BadgeRule? rule;

  BadgeItem({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    this.image,
    required this.icon,
    this.iconUrl,
    this.iconUrlLocked,
    this.color,
    required this.rewardTokens,
    this.gift,
    required this.earned,
    this.earnedAt,
    required this.rewardPaid,
    this.progress,
    this.rule,
  });

  factory BadgeItem.fromJson(Map<String, dynamic> json) {
    final gift = _map(json['gift']);
    final progress = _map(json['progress']);
    final rule = _map(json['rule']);
    return BadgeItem(
      id: _int(json['id']),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      image: (json['image'] as String?)?.trim().isEmpty ?? true
          ? null
          : json['image'] as String,
      icon: json['icon'] as String? ?? 'medal',
      iconUrl: json['icon_url'] as String?,
      iconUrlLocked: json['icon_url_locked'] as String?,
      color: json['color'] as String?,
      rewardTokens: _int(json['reward_tokens']),
      gift: gift != null ? GiftProduct.fromJson(gift) : null,
      earned: json['earned'] == true,
      earnedAt: json['earned_at'] as String?,
      rewardPaid: _int(json['reward_paid']),
      progress: progress != null ? BadgeProgress.fromJson(progress) : null,
      rule: rule != null ? BadgeRule.fromJson(rule) : null,
    );
  }
}

class BadgeProgress {
  final int current;
  final int target;
  final int percent;

  BadgeProgress({
    required this.current,
    required this.target,
    required this.percent,
  });

  double get fraction => target > 0
      ? (current / target).clamp(0.0, 1.0)
      : (percent / 100).clamp(0.0, 1.0);

  factory BadgeProgress.fromJson(Map<String, dynamic> json) {
    return BadgeProgress(
      current: _int(json['current']),
      target: _int(json['target']),
      percent: _int(json['percent']),
    );
  }
}

/// Rozetin kazanma kuralı (`rule` alanı).
class BadgeRule {
  /// `scan_count` veya `manual`.
  final String type;

  /// `all`, `category`, `product`; `manual` rozetlerde null.
  final String? scope;
  final int count;

  /// 0 ise süre sınırı yok.
  final int days;
  final BadgeRuleTarget? product;
  final BadgeRuleTarget? category;

  BadgeRule({
    required this.type,
    this.scope,
    required this.count,
    this.days = 0,
    this.product,
    this.category,
  });

  /// Tek ürün kuralındaki ürün; diğer kapsamlarda null.
  BadgeRuleTarget? get targetProduct => scope == 'product' ? product : null;

  /// Kullanıcıya gösterilecek kural cümlesi; elle verilen rozette null.
  /// İlgili ürün/kategori gelmezse genel metne düşülür.
  String? get summary {
    if (type != 'scan_count' || count <= 0) return null;
    final productName = targetProduct?.name ?? '';
    final categoryName = scope == 'category' ? category?.name ?? '' : '';
    final base = productName.isNotEmpty
        ? '$productName ürününden $count kez okut'
        : categoryName.isNotEmpty
        ? '$categoryName kategorisinden $count ürün okut'
        : '$count ürün okut';
    return days > 0 ? '$base ($days gün içinde)' : base;
  }

  factory BadgeRule.fromJson(Map<String, dynamic> json) {
    final product = _map(json['product']);
    final category = _map(json['category']);
    return BadgeRule(
      type: json['type'] as String? ?? '',
      scope: json['scope'] as String?,
      count: _int(json['count']),
      days: _int(json['days']),
      product: product != null ? BadgeRuleTarget.fromJson(product) : null,
      category: category != null ? BadgeRuleTarget.fromJson(category) : null,
    );
  }
}

/// Kuralın bağlı olduğu ürün ya da kategori.
class BadgeRuleTarget {
  final int id;
  final String name;
  final String? image;

  BadgeRuleTarget({required this.id, required this.name, this.image});

  factory BadgeRuleTarget.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as String?;
    return BadgeRuleTarget(
      id: _int(json['id']),
      name: json['name'] as String? ?? '',
      image: (image == null || image.trim().isEmpty) ? null : image,
    );
  }
}
