import 'qr_verify_response.dart' show GiftProduct;

int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

Map<String, dynamic>? _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

GiftProduct? _giftProduct(dynamic v) {
  final m = _map(v);
  return m != null ? GiftProduct.fromJson(m) : null;
}

/// GET /referral cevabı.
class ReferralSummary {
  final bool enabled;
  final String code;
  final String shareText;
  final ReferralRules rules;
  final ReferredBy? referredBy;
  final ReferralStats stats;
  final List<ReferralInvite> invites;

  ReferralSummary({
    required this.enabled,
    required this.code,
    required this.shareText,
    required this.rules,
    this.referredBy,
    required this.stats,
    required this.invites,
  });

  factory ReferralSummary.fromJson(Map<String, dynamic> json) {
    return ReferralSummary(
      enabled: json['enabled'] != false,
      code: json['code'] as String? ?? '',
      shareText: json['share_text'] as String? ?? '',
      rules: ReferralRules.fromJson(_map(json['rules']) ?? const {}),
      referredBy: _map(json['referred_by']) != null
          ? ReferredBy.fromJson(_map(json['referred_by'])!)
          : null,
      stats: ReferralStats.fromJson(_map(json['stats']) ?? const {}),
      invites: (json['invites'] is List)
          ? (json['invites'] as List)
                .map(_map)
                .whereType<Map<String, dynamic>>()
                .map(ReferralInvite.fromJson)
                .toList()
          : const [],
    );
  }
}

class ReferralRules {
  final int requiredScans;
  final int inviterReward;
  final int inviteeReward;
  final GiftProduct? inviterGift;
  final GiftProduct? inviteeGift;
  final int maxInvites;
  final bool canApply;

  ReferralRules({
    required this.requiredScans,
    required this.inviterReward,
    required this.inviteeReward,
    this.inviterGift,
    this.inviteeGift,
    required this.maxInvites,
    required this.canApply,
  });

  factory ReferralRules.fromJson(Map<String, dynamic> json) {
    return ReferralRules(
      requiredScans: _int(json['required_scans']),
      inviterReward: _int(json['inviter_reward']),
      inviteeReward: _int(json['invitee_reward']),
      inviterGift: _giftProduct(json['inviter_gift']),
      inviteeGift: _giftProduct(json['invitee_gift']),
      maxInvites: _int(json['max_invites']),
      canApply: json['can_apply'] == true,
    );
  }
}

class ReferredBy {
  final String name;
  final String status;
  final int scans;
  final int required;
  final int reward;
  final int earned;

  ReferredBy({
    required this.name,
    required this.status,
    required this.scans,
    required this.required,
    required this.reward,
    required this.earned,
  });

  bool get isRewarded => status == 'rewarded';

  factory ReferredBy.fromJson(Map<String, dynamic> json) {
    return ReferredBy(
      name: json['name'] as String? ?? '',
      status: json['status'] as String? ?? '',
      scans: _int(json['scans']),
      required: _int(json['required']),
      reward: _int(json['reward']),
      earned: _int(json['earned']),
    );
  }
}

class ReferralStats {
  final int invited;
  final int pending;
  final int rewarded;
  final int totalEarned;

  ReferralStats({
    required this.invited,
    required this.pending,
    required this.rewarded,
    required this.totalEarned,
  });

  factory ReferralStats.fromJson(Map<String, dynamic> json) {
    return ReferralStats(
      invited: _int(json['invited']),
      pending: _int(json['pending']),
      rewarded: _int(json['rewarded']),
      totalEarned: _int(json['total_earned']),
    );
  }
}

class ReferralInvite {
  final int id;
  final String name;

  /// `pending` · `rewarded` · `cancelled`
  final String status;
  final int scans;
  final int required;
  final int reward;
  final int earned;
  final String? joinedAt;
  final String? rewardedAt;

  ReferralInvite({
    required this.id,
    required this.name,
    required this.status,
    required this.scans,
    required this.required,
    required this.reward,
    required this.earned,
    this.joinedAt,
    this.rewardedAt,
  });

  factory ReferralInvite.fromJson(Map<String, dynamic> json) {
    return ReferralInvite(
      id: _int(json['id']),
      name: json['name'] as String? ?? '',
      status: json['status'] as String? ?? '',
      scans: _int(json['scans']),
      required: _int(json['required']),
      reward: _int(json['reward']),
      earned: _int(json['earned']),
      joinedAt: json['joined_at'] as String?,
      rewardedAt: json['rewarded_at'] as String?,
    );
  }
}

/// Kayıt cevabındaki ve /referral/apply cevabındaki davet sonucu.
class ReferralApplyResult {
  final bool applied;
  final String result;
  final String message;

  ReferralApplyResult({
    required this.applied,
    required this.result,
    required this.message,
  });

  factory ReferralApplyResult.fromJson(Map<String, dynamic> json) {
    return ReferralApplyResult(
      applied: json['applied'] == true || json['success'] == true,
      result: json['result'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}
