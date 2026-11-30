// Kampanya uçları için örnek cevaplar (Postman koleksiyonundaki örnekler +
// birleşik modüllerin diğer varyasyonları). Önizleme ve testler kullanır.
const _gift = {'id': 101, 'name': 'Hediye Çizme', 'image': null};

final counterJson = {
  'success': true,
  'campaigns': [
    {
      'id': 2, 'name': 'Aylık Hedef', 'description': 'Bu ay 20 barkod okut, 1.000 DryPara kazan',
      'starts_at': '2026-11-01T00:00:00+00:00', 'ends_at': '2026-12-31T20:59:00+00:00',
      'period_type': 'month', 'window_hours': null, 'eligible': true, 'completed': false,
      'current': 14, 'target': 20, 'percent': 70,
      'tiers': [
        {'count': 20, 'reward_tokens': 1000, 'gift': null, 'reached': false},
        {'count': 40, 'reward_tokens': 2500, 'gift': _gift, 'reached': false},
      ],
      'badge': null,
    },
    {
      'id': 8, 'name': 'Hızlı Görev', 'description': '72 saatte 5 ürün okut, 500 DryPara kazan',
      'starts_at': '2026-11-20T00:00:00+00:00', 'ends_at': '2026-12-10T20:59:00+00:00',
      'period_type': 'sliding', 'window_hours': 72, 'eligible': true, 'completed': false,
      'current': 3, 'target': 5, 'percent': 60,
      'tiers': [
        {'count': 5, 'reward_tokens': 500, 'gift': null, 'reached': false},
      ],
    },
  ],
};

final setJson = {
  'success': true,
  'set_campaigns': [
    {
      'id': 3, 'name': 'Seri Tamamlama', 'description': '3 farklı gruptan birer ürün okut',
      'starts_at': '2026-11-01T00:00:00+00:00', 'ends_at': '2026-12-31T20:59:00+00:00',
      'period_type': 'campaign', 'reward_tokens': 400, 'gift': _gift, 'completed': false,
      'group_mode': 'list', 'min_groups': 3, 'min_per_group': 1, 'groups_done': 2,
      'total': {'current': 3, 'target': 0},
      'groups': [
        {'category_id': 10, 'name': 'Astar', 'count': 1, 'required': 1, 'done': true},
        {'category_id': 20, 'name': 'Su Yalıtımı', 'count': 1, 'required': 1, 'done': true},
        {'category_id': 30, 'name': 'Tamir Harcı', 'count': 0, 'required': 1, 'done': false},
      ],
      'percent': 66,
    },
    {
      'id': 9, 'name': 'Karma Sepet', 'description': '3 farklı gruptan toplam 10 ürün okut',
      'starts_at': '2026-11-01T00:00:00+00:00', 'ends_at': '2026-12-31T20:59:00+00:00',
      'period_type': 'month', 'reward_tokens': 750, 'gift': null, 'completed': false,
      'group_mode': 'any', 'min_groups': 3, 'min_per_group': 1, 'groups_done': 1,
      'total': {'current': 6, 'target': 10}, 'groups': null, 'percent': 45,
    },
  ],
};

final firstUseJson = {
  'success': true,
  'first_use_campaigns': [
    {
      'id': 4, 'name': 'İlk Kullanım Ödülü', 'description': 'Yeni gruptan ilk 3 barkodu okut',
      'starts_at': '2026-11-01T00:00:00+00:00', 'ends_at': '2026-12-31T20:59:00+00:00',
      'reward_tokens': 500, 'gift': null, 'required_count': 3, 'window_days': 0,
      'max_groups': 0, 'groups_rewarded': 1, 'group_mode': 'any',
      'groups': [
        {'category_id': 10, 'name': 'Astar', 'status': 'done', 'count': 3, 'required': 3, 'expires_at': null},
        {'category_id': 20, 'name': 'Su Yalıtımı', 'status': 'progress', 'count': 1, 'required': 3, 'expires_at': null},
        {'category_id': 30, 'name': 'Tamir Harcı', 'status': 'available', 'count': 0, 'required': 3, 'expires_at': null},
        {'category_id': 40, 'name': 'Boya', 'status': 'unavailable', 'count': 0, 'required': 3, 'expires_at': null},
      ],
    },
  ],
};

final streakJson = {
  'success': true,
  'streak_campaigns': [
    {
      'id': 5, 'name': 'Sadakat Bonusu', 'description': 'Üst üste 3 ay en az 10 barkod',
      'starts_at': '2026-10-01T00:00:00+00:00', 'ends_at': '2026-12-31T20:59:00+00:00',
      'period_unit': 'month', 'periods_required': 3, 'min_per_period': 10,
      'reward_tokens': 1000, 'gift': null, 'repeatable': false, 'group_mode': 'any',
      'groups': null, 'times_earned': 0, 'completed': false, 'streak': 2,
      'periods': [
        {'key': '2026-09', 'start': '2026-09-01', 'end': '2026-09-30', 'count': 10, 'target': 10, 'done': true, 'is_current': false, 'used': false},
        {'key': '2026-10', 'start': '2026-10-01', 'end': '2026-10-31', 'count': 10, 'target': 10, 'done': true, 'is_current': false, 'used': false},
        {'key': '2026-11', 'start': '2026-11-01', 'end': '2026-11-30', 'count': 4, 'target': 10, 'done': false, 'is_current': true, 'used': false},
      ],
      'percent': 66,
    },
  ],
};

final multiplierJson = {
  'success': true,
  'multiplier_campaigns': [
    {
      'id': 6, 'name': 'Haftanın Ürünü', 'description': 'Bu hafta POLİZO okutana %50 ek DryPara',
      'starts_at': '2026-11-23T21:00:00+00:00', 'ends_at': '2026-11-30T20:59:00+00:00',
      'bonus_type': 'percent', 'bonus_value': 50, 'scope_type': 'products', 'category': null,
      'products': [{'id': 7, 'name': 'POLİZO 20 kg'}], 'cities': null, 'eligible': true,
      'times_applied': 3, 'total_bonus_earned': 15,
    },
    {
      'id': 7, 'name': "İzmir'e Özel", 'description': "İzmir'deki ustalara %50 ek",
      'starts_at': '2026-11-01T00:00:00+00:00', 'ends_at': null,
      'bonus_type': 'percent', 'bonus_value': 50, 'scope_type': 'category',
      'category': {'id': 10, 'name': 'Astar'}, 'products': null, 'cities': ['İzmir'],
      'eligible': false, 'times_applied': 0, 'total_bonus_earned': 0,
    },
  ],
};
