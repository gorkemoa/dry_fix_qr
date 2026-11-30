class QrVerifyResponse {
  final bool success;
  final String result;
  final String message;
  final int? earned;
  final int? balance;
  final QrVerifyDetail? qr;
  final ProductVerifyDetail? product;

  // Kampanya ödülleri (yalnızca ödül varsa gelir)
  final ReferralScanStatus? referral;
  final List<BadgeEarned> badgesEarned;
  final List<CampaignEarned> campaignsEarned;
  final List<SetCampaignEarned> setCampaignsEarned;
  final List<FirstUseEarned> firstUseEarned;
  final List<StreakEarned> streakEarned;
  final List<MultiplierEarned> multiplierEarned;

  QrVerifyResponse({
    required this.success,
    required this.result,
    required this.message,
    this.earned,
    this.balance,
    this.qr,
    this.product,
    this.referral,
    this.badgesEarned = const [],
    this.campaignsEarned = const [],
    this.setCampaignsEarned = const [],
    this.firstUseEarned = const [],
    this.streakEarned = const [],
    this.multiplierEarned = const [],
  });

  /// Gösterilecek herhangi bir kampanya ödülü/davet bilgisi var mı?
  bool get hasRewards =>
      (referral != null) ||
      badgesEarned.isNotEmpty ||
      campaignsEarned.isNotEmpty ||
      setCampaignsEarned.isNotEmpty ||
      firstUseEarned.isNotEmpty ||
      streakEarned.isNotEmpty ||
      multiplierEarned.isNotEmpty;

  /// Kampanya ödüllerinden gelen ek DryPara toplamı.
  int get bonusTokens =>
      (referral?.isRewarded == true ? referral!.earned : 0) +
      badgesEarned.fold<int>(0, (s, e) => s + e.rewardTokens) +
      campaignsEarned.fold<int>(0, (s, e) => s + e.rewardTokens) +
      setCampaignsEarned.fold<int>(0, (s, e) => s + e.rewardTokens) +
      firstUseEarned.fold<int>(0, (s, e) => s + e.rewardTokens) +
      streakEarned.fold<int>(0, (s, e) => s + e.rewardTokens) +
      multiplierEarned.fold<int>(0, (s, e) => s + e.bonusTokens);

  /// Bu okutmayla kazanılan toplam DryPara (QR + ödüller).
  int get totalEarned => (earned ?? qr?.tokenValue ?? 0) + bonusTokens;

  /// Kazanılan tüm hediyeler (tekilleştirilmiş).
  List<GiftItem> get gifts {
    final all = <GiftItem?>[
      referral?.gift,
      ...badgesEarned.map((e) => e.gift),
      ...campaignsEarned.map((e) => e.gift),
      ...setCampaignsEarned.map((e) => e.gift),
      ...firstUseEarned.map((e) => e.gift),
      ...streakEarned.map((e) => e.gift),
    ];
    final seen = <int>{};
    return [
      for (final g in all)
        if (g != null && seen.add(g.id)) g,
    ];
  }

  factory QrVerifyResponse.fromJson(Map<String, dynamic> json) {
    return QrVerifyResponse(
      success: json['success'] as bool,
      result: json['result'] as String? ?? '',
      message: json['message'] as String? ?? '',
      earned: json['earned'] as int?,
      balance: json['balance'] as int?,
      qr: json['qr'] != null ? QrVerifyDetail.fromJson(json['qr']) : null,
      product: json['product'] != null
          ? ProductVerifyDetail.fromJson(json['product'])
          : null,
      referral: json['referral'] is Map<String, dynamic>
          ? ReferralScanStatus.fromJson(json['referral'])
          : null,
      badgesEarned: _list(json['badges_earned'], BadgeEarned.fromJson),
      campaignsEarned: _list(json['campaigns_earned'], CampaignEarned.fromJson),
      setCampaignsEarned: _list(
        json['set_campaigns_earned'],
        SetCampaignEarned.fromJson,
      ),
      firstUseEarned: _list(json['first_use_earned'], FirstUseEarned.fromJson),
      streakEarned: _list(json['streak_earned'], StreakEarned.fromJson),
      multiplierEarned: _list(
        json['multiplier_earned'],
        MultiplierEarned.fromJson,
      ),
    );
  }
}

List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw is! List) return const [];
  return raw.whereType<Map<String, dynamic>>().map(fromJson).toList();
}

int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

GiftItem? _gift(dynamic v) =>
    v is Map<String, dynamic> ? GiftItem.fromJson(v) : null;

/// Okutma cevabındaki `referral` alanı.
/// `status`: `pending` (kalan okutma `remaining`) veya `rewarded`.
class ReferralScanStatus {
  final String status;
  final int scans;
  final int required;
  final int remaining;
  final int earned;
  final GiftItem? gift;

  ReferralScanStatus({
    required this.status,
    required this.scans,
    required this.required,
    required this.remaining,
    required this.earned,
    this.gift,
  });

  bool get isRewarded => status == 'rewarded';

  factory ReferralScanStatus.fromJson(Map<String, dynamic> json) {
    return ReferralScanStatus(
      status: json['status'] as String? ?? '',
      scans: _int(json['scans']),
      required: _int(json['required']),
      remaining: _int(json['remaining']),
      earned: _int(json['earned']),
      gift: _gift(json['gift']),
    );
  }
}

/// Hediye ürün (okutma cevabı ve /gifts için ortak).
class GiftItem {
  final int id;
  final String status;
  final String statusLabel;
  final bool stockWaiting;
  final String source;
  final String sourceName;
  final GiftProduct? product;
  final String? createdAt;
  final String? shippedAt;
  final String? deliveredAt;

  GiftItem({
    required this.id,
    required this.status,
    required this.statusLabel,
    required this.stockWaiting,
    required this.source,
    required this.sourceName,
    this.product,
    this.createdAt,
    this.shippedAt,
    this.deliveredAt,
  });

  factory GiftItem.fromJson(Map<String, dynamic> json) {
    return GiftItem(
      id: _int(json['id']),
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      stockWaiting: json['stock_waiting'] == true,
      source: json['source'] as String? ?? '',
      sourceName: json['source_name'] as String? ?? '',
      product: json['product'] is Map<String, dynamic>
          ? GiftProduct.fromJson(json['product'])
          : null,
      createdAt: json['created_at'] as String?,
      shippedAt: json['shipped_at'] as String?,
      deliveredAt: json['delivered_at'] as String?,
    );
  }
}

/// Hediye ürün kartı: `{id, name, image}`.
class GiftProduct {
  final int id;
  final String name;
  final String? image;

  GiftProduct({required this.id, required this.name, this.image});

  factory GiftProduct.fromJson(Map<String, dynamic> json) {
    return GiftProduct(
      id: _int(json['id']),
      name: json['name'] as String? ?? '',
      image: json['image'] as String?,
    );
  }
}

class BadgeEarned {
  final int id;
  final String code;
  final String name;
  final String? icon;
  final String? color;
  final int rewardTokens;
  final GiftItem? gift;

  BadgeEarned({
    required this.id,
    required this.code,
    required this.name,
    this.icon,
    this.color,
    required this.rewardTokens,
    this.gift,
  });

  factory BadgeEarned.fromJson(Map<String, dynamic> json) {
    return BadgeEarned(
      id: _int(json['id']),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      rewardTokens: _int(json['reward_tokens']),
      gift: _gift(json['gift']),
    );
  }
}

class CampaignEarned {
  final int campaignId;
  final String name;
  final int tier;
  final int rewardTokens;
  final GiftItem? gift;

  CampaignEarned({
    required this.campaignId,
    required this.name,
    required this.tier,
    required this.rewardTokens,
    this.gift,
  });

  factory CampaignEarned.fromJson(Map<String, dynamic> json) {
    return CampaignEarned(
      campaignId: _int(json['campaign_id']),
      name: json['name'] as String? ?? '',
      tier: _int(json['tier']),
      rewardTokens: _int(json['reward_tokens']),
      gift: _gift(json['gift']),
    );
  }
}

class SetCampaignEarned {
  final int setCampaignId;
  final String name;
  final int rewardTokens;
  final GiftItem? gift;

  SetCampaignEarned({
    required this.setCampaignId,
    required this.name,
    required this.rewardTokens,
    this.gift,
  });

  factory SetCampaignEarned.fromJson(Map<String, dynamic> json) {
    return SetCampaignEarned(
      setCampaignId: _int(json['set_campaign_id']),
      name: json['name'] as String? ?? '',
      rewardTokens: _int(json['reward_tokens']),
      gift: _gift(json['gift']),
    );
  }
}

class FirstUseEarned {
  final int firstUseCampaignId;
  final String name;
  final String groupName;
  final int rewardTokens;
  final GiftItem? gift;

  FirstUseEarned({
    required this.firstUseCampaignId,
    required this.name,
    required this.groupName,
    required this.rewardTokens,
    this.gift,
  });

  factory FirstUseEarned.fromJson(Map<String, dynamic> json) {
    return FirstUseEarned(
      firstUseCampaignId: _int(json['first_use_campaign_id']),
      name: json['name'] as String? ?? '',
      groupName: json['group_name'] as String? ?? '',
      rewardTokens: _int(json['reward_tokens']),
      gift: _gift(json['gift']),
    );
  }
}

class StreakEarned {
  final int streakCampaignId;
  final String name;
  final int rewardTokens;
  final GiftItem? gift;

  StreakEarned({
    required this.streakCampaignId,
    required this.name,
    required this.rewardTokens,
    this.gift,
  });

  factory StreakEarned.fromJson(Map<String, dynamic> json) {
    return StreakEarned(
      streakCampaignId: _int(json['streak_campaign_id']),
      name: json['name'] as String? ?? '',
      rewardTokens: _int(json['reward_tokens']),
      gift: _gift(json['gift']),
    );
  }
}

class MultiplierEarned {
  final int multiplierCampaignId;
  final String name;
  final int baseTokens;
  final int bonusTokens;

  MultiplierEarned({
    required this.multiplierCampaignId,
    required this.name,
    required this.baseTokens,
    required this.bonusTokens,
  });

  factory MultiplierEarned.fromJson(Map<String, dynamic> json) {
    return MultiplierEarned(
      multiplierCampaignId: _int(json['multiplier_campaign_id']),
      name: json['name'] as String? ?? '',
      baseTokens: _int(json['base_tokens']),
      bonusTokens: _int(json['bonus_tokens']),
    );
  }
}

class QrVerifyDetail {
  final int id;
  final String code;
  final int tokenValue;
  final String status;
  final int productId;
  final int? usedByUserId;
  final String? usedAt;
  final String? expiresAt;

  QrVerifyDetail({
    required this.id,
    required this.code,
    required this.tokenValue,
    required this.status,
    required this.productId,
    this.usedByUserId,
    this.usedAt,
    this.expiresAt,
  });

  factory QrVerifyDetail.fromJson(Map<String, dynamic> json) {
    return QrVerifyDetail(
      id: json['id'] as int,
      code: json['code'] as String,
      tokenValue: json['token_value'] as int,
      status: json['status'] as String,
      productId: json['product_id'] as int,
      usedByUserId: json['used_by_user_id'] as int?,
      usedAt: json['used_at'] as String?,
      expiresAt: json['expires_at'] as String?,
    );
  }
}

class ProductVerifyDetail {
  final int id;
  final String name;
  final String image;
  final String price;
  final int tokenPrice;
  final int stock;
  final bool isActive;

  ProductVerifyDetail({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.tokenPrice,
    required this.stock,
    required this.isActive,
  });

  factory ProductVerifyDetail.fromJson(Map<String, dynamic> json) {
    return ProductVerifyDetail(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      image: json['image'] as String? ?? '',
      price: json['price']?.toString() ?? '',
      tokenPrice: _int(json['token_price']),
      stock: _int(json['stock']),
      isActive: json['is_active'] == true,
    );
  }
}
