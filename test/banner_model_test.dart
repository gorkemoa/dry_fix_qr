import 'package:flutter_test/flutter_test.dart';
import 'package:dry_fix_qr/models/banner_model.dart';

void main() {
  test('sınırsız tarihli (null) banner listeyi bozmaz', () {
    final r = BannerResponse.fromJson({
      'success': true,
      'data': [
        {'id': 4, 'title': 'Bol Kazançlar', 'image': 'x.jpg', 'product_id': 24, 'sort_order': 1,
         'click_count': 0, 'starts_at': null, 'ends_at': null,
         'product': {'id': 24, 'name': 'CER 707', 'image': 'p.png', 'price': null, 'token_price': 500}},
        {'id': 1, 'title': 'KIBRIS TURU', 'image': 'y.jpg', 'product_id': 108, 'sort_order': 2,
         'click_count': 19, 'starts_at': '2026-03-04T07:02:00+00:00', 'ends_at': '2026-12-01T07:02:00+00:00',
         'product': {'id': 108, 'name': 'Kıbrıs Paket Tur', 'image': 'k.png', 'price': '0.00', 'token_price': 90000}},
      ],
    });
    expect(r.data.length, 2);
    expect(r.data.first.startsAt, '');
    expect(r.data.first.product!.price, '');
    expect(r.data.last.title, 'KIBRIS TURU');
  });
}
