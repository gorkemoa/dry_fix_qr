// /history için örnek cevap: dokümandaki örnekler + yeni hareket türlerinin hepsi.
Map<String, dynamic> _h(int id, int amount, String reason, String note, {Map<String, dynamic>? qr, String dir = 'credit'}) => {
      'id': id, 'direction': dir, 'token_amount': amount, 'reason': reason, 'note': note,
      'qr': qr, 'order_id': null, 'created_at': '2026-11-26T09:${(id % 60).toString().padLeft(2, '0')}:00+00:00',
    };

const _qrNoProduct = {'id': 8812, 'code': 'DFX-AB12-CD34', 'product_id': 7, 'product': null};

final historyJson = {
  'success': true,
  'data': [
    _h(901, 5, 'campaign_reward', 'Çarpan kampanyası: Haftanın Ürünü (%50 ek)', qr: _qrNoProduct),
    _h(900, 10, 'qr_scan', 'QR okuma kazancı: DFX-AB12-CD34', qr: _qrNoProduct),
    _h(899, 1000, 'campaign_reward', 'Kampanya ödülü: Aylık Hedef'),
    _h(898, 400, 'campaign_reward', 'Set kampanyası ödülü: Seri Tamamlama'),
    _h(897, 500, 'campaign_reward', 'İlk kullanım ödülü: Su Yalıtımı'),
    _h(896, 1000, 'campaign_reward', 'Süreklilik bonusu: Sadakat Bonusu'),
    _h(895, 60, 'badge_reward', 'Rozet ödülü: Astar Ustası'),
    _h(894, 500, 'referral_inviter', 'Davet ödülü (davet ettiğiniz Veli K.) #31'),
    _h(880, 500, 'referral_invitee', 'Davet ödülü (davetle katıldınız) #31'),
    _h(870, 25, 'some_future_reason', 'Yeni bir ödül türü'),
  ],
  'meta': {'current_page': 1, 'per_page': 20, 'total': 10, 'last_page': 1},
};
