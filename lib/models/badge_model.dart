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
  });

  factory BadgeItem.fromJson(Map<String, dynamic> json) {
    final gift = _map(json['gift']);
    final progress = _map(json['progress']);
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
