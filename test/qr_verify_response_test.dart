import 'package:flutter_test/flutter_test.dart';
import 'package:dry_fix_qr/models/qr_verify_response.dart';

void main() {
  test('tüm ödül türleri ve null price parse edilir', () {
    final json = {
      'success': true, 'result': 'redeemed', 'message': 'ok', 'earned': 10, 'balance': 245,
      'qr': {'id': 1, 'code': 'X', 'token_value': 10, 'status': 'used', 'product_id': 7},
      'product': {'id': 7, 'name': 'POLİZO', 'image': 'u', 'price': null, 'token_price': 0, 'stock': 100, 'is_active': true},
      'referral': {'status': 'pending', 'scans': 3, 'required': 5, 'remaining': 2},
      'badges_earned': [{'id': 3, 'code': 'a', 'name': 'Astar Ustası', 'color': '#465fff', 'reward_tokens': 60,
        'gift': {'id': 12, 'status': 'pending', 'status_label': 'Bekliyor', 'stock_waiting': false, 'source': 'set', 'source_name': 'S',
          'product': {'id': 101, 'name': 'Hediye Çizme', 'image': 'g'}}}],
      'campaigns_earned': [{'campaign_id': 2, 'name': 'Aylık', 'tier': 20, 'reward_tokens': 1000, 'badge': null, 'gift': null}],
      'set_campaigns_earned': [{'set_campaign_id': 3, 'name': 'Seri', 'reward_tokens': 400,
        'gift': {'id': 12, 'status': 'pending', 'product': {'id': 101, 'name': 'Hediye Çizme'}}}],
      'first_use_earned': [{'first_use_campaign_id': 4, 'name': 'İlk', 'category_id': 20, 'group_name': 'Su Yalıtımı', 'reward_tokens': 500, 'gift': null}],
      'streak_earned': [{'streak_campaign_id': 5, 'name': 'Sadakat', 'reward_tokens': 1000, 'gift': null}],
      'multiplier_earned': [{'multiplier_campaign_id': 6, 'name': 'Haftanın Ürünü', 'base_tokens': 10, 'bonus_tokens': 5}],
    };
    final r = QrVerifyResponse.fromJson(json);
    expect(r.product!.price, '');
    expect(r.hasRewards, isTrue);
    expect(r.badgesEarned.single.gift!.product!.name, 'Hediye Çizme');
    expect(r.gifts.length, 1); // aynı hediye tekilleştirildi
    expect(r.referral!.remaining, 2);
    expect(r.multiplierEarned.single.bonusTokens, 5);
  });

  test('ödülsüz cevap', () {
    final r = QrVerifyResponse.fromJson({'success': false, 'result': 'not_found', 'message': 'QR bulunamadı'});
    expect(r.hasRewards, isFalse);
    expect(r.gifts, isEmpty);
  });
}
