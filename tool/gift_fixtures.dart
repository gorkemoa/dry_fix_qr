// /gifts için örnek cevap: her durumdan bir hediye.
Map<String, dynamic> _g(int id, String status, String label, String source, String sourceName, String name,
        {bool stock = false, String? shipped, String? delivered}) =>
    {
      'id': id, 'status': status, 'status_label': label, 'stock_waiting': stock,
      'source': source, 'source_name': sourceName,
      'product': {'id': 100 + id, 'name': name, 'image': null},
      'created_at': '2026-11-${(10 + id).toString().padLeft(2, '0')}T12:00:00+00:00',
      'shipped_at': shipped, 'delivered_at': delivered,
    };

final giftsJson = {
  'success': true,
  'gifts': [
    _g(12, 'pending', 'Bekliyor', 'set', 'Seri Tamamlama', 'Hediye Çizme', stock: true),
    _g(11, 'preparing', 'Hazırlanıyor', 'referral', 'Arkadaşını Davet Et', 'DryFix Termos'),
    _g(10, 'shipped', 'Gönderildi', 'campaign', 'Aylık Hedef', 'İş Eldiveni Seti', shipped: '2026-11-24T09:00:00+00:00'),
    _g(9, 'delivered', 'Teslim edildi', 'badge', 'Astar Ustası', 'DryFix Şapka',
        shipped: '2026-11-20T09:00:00+00:00', delivered: '2026-11-22T14:30:00+00:00'),
    _g(8, 'cancelled', 'İptal', 'streak', 'Sadakat Bonusu', 'Mala Seti'),
  ],
};
