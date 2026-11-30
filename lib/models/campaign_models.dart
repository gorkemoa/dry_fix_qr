import 'qr_verify_response.dart' show GiftProduct;

int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

Map<String, dynamic>? _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) f) {
  if (raw is! List) return const [];
  return raw.map(_map).whereType<Map<String, dynamic>>().map(f).toList();
}

GiftProduct? _gift(dynamic v) {
  final m = _map(v);
  return m != null ? GiftProduct.fromJson(m) : null;
}

DateTime? _date(dynamic v) {
  if (v is! String || v.isEmpty) return null;
  return DateTime.tryParse(v)?.toLocal();
}

/// Tüm kampanya türlerinde ortak alanlar.
abstract class CampaignBase {
  int get id;
  String get name;
  String get description;
  DateTime? get startsAt;
  DateTime? get endsAt;
}

// ─────────────── 5. Sayaç (Aylık hedef / Hızlı görev / Kategori uzmanı) ───────────────

class CounterTier {
  final int count;
  final int rewardTokens;
  final GiftProduct? gift;
  final bool reached;

  CounterTier({
    required this.count,
    required this.rewardTokens,
    this.gift,
    required this.reached,
  });

  factory CounterTier.fromJson(Map<String, dynamic> j) => CounterTier(
    count: _int(j['count']),
    rewardTokens: _int(j['reward_tokens']),
    gift: _gift(j['gift']),
    reached: j['reached'] == true,
  );
}

class CounterCampaign implements CampaignBase {
  @override
  final int id;
  @override
  final String name;
  @override
  final String description;
  @override
  final DateTime? startsAt;
  @override
  final DateTime? endsAt;

  /// `campaign` toplam · `month` her ay sıfırlanır · `sliding` hızlı görev
  final String periodType;
  final int? windowHours;
  final bool eligible;
  final bool completed;
  final int current;
  final int target;
  final int percent;
  final List<CounterTier> tiers;

  CounterCampaign({
    required this.id,
    required this.name,
    required this.description,
    this.startsAt,
    this.endsAt,
    required this.periodType,
    this.windowHours,
    required this.eligible,
    required this.completed,
    required this.current,
    required this.target,
    required this.percent,
    required this.tiers,
  });

  /// Bir sonraki ulaşılmamış kademe.
  CounterTier? get nextTier {
    for (final t in tiers) {
      if (!t.reached) return t;
    }
    return null;
  }

  factory CounterCampaign.fromJson(Map<String, dynamic> j) => CounterCampaign(
    id: _int(j['id']),
    name: j['name'] as String? ?? '',
    description: j['description'] as String? ?? '',
    startsAt: _date(j['starts_at']),
    endsAt: _date(j['ends_at']),
    periodType: j['period_type'] as String? ?? 'campaign',
    windowHours: j['window_hours'] == null ? null : _int(j['window_hours']),
    eligible: j['eligible'] != false,
    completed: j['completed'] == true,
    current: _int(j['current']),
    target: _int(j['target']),
    percent: _int(j['percent']),
    tiers: _list(j['tiers'], CounterTier.fromJson),
  );
}

// ─────────────── 6. Set (Seri tamamlama / Karma sepet) ───────────────

class SetGroup {
  final int categoryId;
  final String name;
  final int count;
  final int required;
  final bool done;

  SetGroup({
    required this.categoryId,
    required this.name,
    required this.count,
    required this.required,
    required this.done,
  });

  factory SetGroup.fromJson(Map<String, dynamic> j) => SetGroup(
    categoryId: _int(j['category_id']),
    name: j['name'] as String? ?? '',
    count: _int(j['count']),
    required: _int(j['required']),
    done: j['done'] == true,
  );
}

class SetCampaign implements CampaignBase {
  @override
  final int id;
  @override
  final String name;
  @override
  final String description;
  @override
  final DateTime? startsAt;
  @override
  final DateTime? endsAt;
  final String periodType;
  final int rewardTokens;
  final GiftProduct? gift;
  final bool completed;

  /// `list` seçili gruplar · `any` herhangi gruplar
  final String groupMode;
  final int minGroups;
  final int minPerGroup;
  final int groupsDone;
  final int totalCurrent;
  final int totalTarget;
  final List<SetGroup>? groups;
  final int percent;

  SetCampaign({
    required this.id,
    required this.name,
    required this.description,
    this.startsAt,
    this.endsAt,
    required this.periodType,
    required this.rewardTokens,
    this.gift,
    required this.completed,
    required this.groupMode,
    required this.minGroups,
    required this.minPerGroup,
    required this.groupsDone,
    required this.totalCurrent,
    required this.totalTarget,
    this.groups,
    required this.percent,
  });

  factory SetCampaign.fromJson(Map<String, dynamic> j) {
    final total = _map(j['total']) ?? const {};
    return SetCampaign(
      id: _int(j['id']),
      name: j['name'] as String? ?? '',
      description: j['description'] as String? ?? '',
      startsAt: _date(j['starts_at']),
      endsAt: _date(j['ends_at']),
      periodType: j['period_type'] as String? ?? 'campaign',
      rewardTokens: _int(j['reward_tokens']),
      gift: _gift(j['gift']),
      completed: j['completed'] == true,
      groupMode: j['group_mode'] as String? ?? 'list',
      minGroups: _int(j['min_groups']),
      minPerGroup: _int(j['min_per_group']),
      groupsDone: _int(j['groups_done']),
      totalCurrent: _int(total['current']),
      totalTarget: _int(total['target']),
      groups: j['groups'] is List ? _list(j['groups'], SetGroup.fromJson) : null,
      percent: _int(j['percent']),
    );
  }
}

// ─────────────── 7. İlk kullanım ───────────────

class FirstUseGroup {
  final int categoryId;
  final String name;

  /// `available` · `progress` · `done` · `unavailable`
  final String status;
  final int count;
  final int required;
  final DateTime? expiresAt;

  FirstUseGroup({
    required this.categoryId,
    required this.name,
    required this.status,
    required this.count,
    required this.required,
    this.expiresAt,
  });

  factory FirstUseGroup.fromJson(Map<String, dynamic> j) => FirstUseGroup(
    categoryId: _int(j['category_id']),
    name: j['name'] as String? ?? '',
    status: j['status'] as String? ?? 'available',
    count: _int(j['count']),
    required: _int(j['required']),
    expiresAt: _date(j['expires_at']),
  );
}

class FirstUseCampaign implements CampaignBase {
  @override
  final int id;
  @override
  final String name;
  @override
  final String description;
  @override
  final DateTime? startsAt;
  @override
  final DateTime? endsAt;
  final int rewardTokens;
  final GiftProduct? gift;
  final int requiredCount;
  final int windowDays;
  final int maxGroups;
  final int groupsRewarded;
  final String groupMode;
  final List<FirstUseGroup> groups;

  FirstUseCampaign({
    required this.id,
    required this.name,
    required this.description,
    this.startsAt,
    this.endsAt,
    required this.rewardTokens,
    this.gift,
    required this.requiredCount,
    required this.windowDays,
    required this.maxGroups,
    required this.groupsRewarded,
    required this.groupMode,
    required this.groups,
  });

  factory FirstUseCampaign.fromJson(Map<String, dynamic> j) => FirstUseCampaign(
    id: _int(j['id']),
    name: j['name'] as String? ?? '',
    description: j['description'] as String? ?? '',
    startsAt: _date(j['starts_at']),
    endsAt: _date(j['ends_at']),
    rewardTokens: _int(j['reward_tokens']),
    gift: _gift(j['gift']),
    requiredCount: _int(j['required_count']),
    windowDays: _int(j['window_days']),
    maxGroups: _int(j['max_groups']),
    groupsRewarded: _int(j['groups_rewarded']),
    groupMode: j['group_mode'] as String? ?? 'any',
    groups: _list(j['groups'], FirstUseGroup.fromJson),
  );
}

// ─────────────── 8. Süreklilik ───────────────

class StreakPeriod {
  final String key;
  final String start;
  final String end;
  final int count;
  final int target;
  final bool done;
  final bool isCurrent;
  final bool used;

  StreakPeriod({
    required this.key,
    required this.start,
    required this.end,
    required this.count,
    required this.target,
    required this.done,
    required this.isCurrent,
    required this.used,
  });

  factory StreakPeriod.fromJson(Map<String, dynamic> j) => StreakPeriod(
    key: j['key'] as String? ?? '',
    start: j['start'] as String? ?? '',
    end: j['end'] as String? ?? '',
    count: _int(j['count']),
    target: _int(j['target']),
    done: j['done'] == true,
    isCurrent: j['is_current'] == true,
    used: j['used'] == true,
  );
}

class StreakCampaign implements CampaignBase {
  @override
  final int id;
  @override
  final String name;
  @override
  final String description;
  @override
  final DateTime? startsAt;
  @override
  final DateTime? endsAt;

  /// `month` · `week`
  final String periodUnit;
  final int periodsRequired;
  final int minPerPeriod;
  final int rewardTokens;
  final GiftProduct? gift;
  final bool repeatable;
  final List<String>? groups;
  final int timesEarned;
  final bool completed;
  final int streak;
  final List<StreakPeriod> periods;
  final int percent;

  StreakCampaign({
    required this.id,
    required this.name,
    required this.description,
    this.startsAt,
    this.endsAt,
    required this.periodUnit,
    required this.periodsRequired,
    required this.minPerPeriod,
    required this.rewardTokens,
    this.gift,
    required this.repeatable,
    this.groups,
    required this.timesEarned,
    required this.completed,
    required this.streak,
    required this.periods,
    required this.percent,
  });

  factory StreakCampaign.fromJson(Map<String, dynamic> j) {
    List<String>? groups;
    if (j['groups'] is List) {
      groups = (j['groups'] as List)
          .map((g) => g is Map ? '${g['name'] ?? ''}' : '$g')
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return StreakCampaign(
      id: _int(j['id']),
      name: j['name'] as String? ?? '',
      description: j['description'] as String? ?? '',
      startsAt: _date(j['starts_at']),
      endsAt: _date(j['ends_at']),
      periodUnit: j['period_unit'] as String? ?? 'month',
      periodsRequired: _int(j['periods_required']),
      minPerPeriod: _int(j['min_per_period']),
      rewardTokens: _int(j['reward_tokens']),
      gift: _gift(j['gift']),
      repeatable: j['repeatable'] == true,
      groups: groups,
      timesEarned: _int(j['times_earned']),
      completed: j['completed'] == true,
      streak: _int(j['streak']),
      periods: _list(j['periods'], StreakPeriod.fromJson),
      percent: _int(j['percent']),
    );
  }
}

// ─────────────── 9. Çarpan (Haftanın ürünü / Bölgesel) ───────────────

class NamedRef {
  final int id;
  final String name;
  NamedRef({required this.id, required this.name});

  factory NamedRef.fromJson(Map<String, dynamic> j) =>
      NamedRef(id: _int(j['id']), name: j['name'] as String? ?? '');
}

class MultiplierCampaign implements CampaignBase {
  @override
  final int id;
  @override
  final String name;
  @override
  final String description;
  @override
  final DateTime? startsAt;
  @override
  final DateTime? endsAt;

  /// `percent` · `fixed`
  final String bonusType;
  final int bonusValue;

  /// `all` · `category` · `products`
  final String scopeType;
  final NamedRef? category;
  final List<NamedRef>? products;
  final List<String>? cities;
  final bool eligible;
  final int timesApplied;
  final int totalBonusEarned;

  MultiplierCampaign({
    required this.id,
    required this.name,
    required this.description,
    this.startsAt,
    this.endsAt,
    required this.bonusType,
    required this.bonusValue,
    required this.scopeType,
    this.category,
    this.products,
    this.cities,
    required this.eligible,
    required this.timesApplied,
    required this.totalBonusEarned,
  });

  bool get isRegional => (cities ?? const []).isNotEmpty;

  factory MultiplierCampaign.fromJson(Map<String, dynamic> j) {
    final cat = _map(j['category']);
    return MultiplierCampaign(
      id: _int(j['id']),
      name: j['name'] as String? ?? '',
      description: j['description'] as String? ?? '',
      startsAt: _date(j['starts_at']),
      endsAt: _date(j['ends_at']),
      bonusType: j['bonus_type'] as String? ?? 'percent',
      bonusValue: _int(j['bonus_value']),
      scopeType: j['scope_type'] as String? ?? 'all',
      category: cat != null ? NamedRef.fromJson(cat) : null,
      products: j['products'] is List ? _list(j['products'], NamedRef.fromJson) : null,
      cities: j['cities'] is List
          ? (j['cities'] as List).map((c) => '$c').toList()
          : null,
      eligible: j['eligible'] != false,
      timesApplied: _int(j['times_applied']),
      totalBonusEarned: _int(j['total_bonus_earned']),
    );
  }
}

/// Liste uçlarının cevaplarını ayrıştırır.
class CampaignParsers {
  static List<CounterCampaign> counters(dynamic json) =>
      _list(_map(json)?['campaigns'], CounterCampaign.fromJson);
  static List<SetCampaign> sets(dynamic json) =>
      _list(_map(json)?['set_campaigns'], SetCampaign.fromJson);
  static List<FirstUseCampaign> firstUse(dynamic json) =>
      _list(_map(json)?['first_use_campaigns'], FirstUseCampaign.fromJson);
  static List<StreakCampaign> streaks(dynamic json) =>
      _list(_map(json)?['streak_campaigns'], StreakCampaign.fromJson);
  static List<MultiplierCampaign> multipliers(dynamic json) =>
      _list(_map(json)?['multiplier_campaigns'], MultiplierCampaign.fromJson);
}
