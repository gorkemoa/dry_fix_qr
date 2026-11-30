import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dry_fix_qr/models/qr_verify_response.dart';
import 'package:dry_fix_qr/views/qr_scanner/qr_success_view.dart';

void main() {
  testWidgets('tüm ödüllerle başarı ekranı hatasız çizilir', (tester) async {
    final gift = {'id': 12, 'status': 'pending', 'status_label': 'Bekliyor', 'stock_waiting': true,
      'product': {'id': 101, 'name': 'Hediye Çizme', 'image': null}};
    final r = QrVerifyResponse.fromJson({
      'success': true, 'result': 'redeemed', 'message': 'ok', 'earned': 10, 'balance': 245,
      'product': {'id': 7, 'name': 'POLİZO 20 kg', 'image': '', 'price': null, 'token_price': 0, 'stock': 1, 'is_active': true},
      'referral': {'status': 'pending', 'scans': 3, 'required': 5, 'remaining': 2},
      'badges_earned': [{'id': 3, 'name': 'Astar Ustası', 'color': '#465fff', 'reward_tokens': 60, 'gift': gift}],
      'campaigns_earned': [{'campaign_id': 2, 'name': 'Aylık Hedef', 'tier': 20, 'reward_tokens': 1000}],
      'set_campaigns_earned': [{'set_campaign_id': 3, 'name': 'Seri Tamamlama', 'reward_tokens': 400, 'gift': gift}],
      'first_use_earned': [{'first_use_campaign_id': 4, 'name': 'İlk Kullanım Ödülü', 'group_name': 'Su Yalıtımı', 'reward_tokens': 500}],
      'streak_earned': [{'streak_campaign_id': 5, 'name': 'Sadakat Bonusu', 'reward_tokens': 1000}],
      'multiplier_earned': [{'multiplier_campaign_id': 6, 'name': 'Haftanın Ürünü', 'base_tokens': 10, 'bonus_tokens': 5}],
    });
    await tester.pumpWidget(MaterialApp(home: QrSuccessView(response: r)));
    await tester.pump();
    expect(find.text('Tebrikler !'), findsOneWidget);
    
    await tester.pumpAndSettle();
    expect(find.text('+2.975'), findsNWidgets(2)); // maskot tabelası + toplam satırı
    expect(find.text('Haftanın Ürünü'), findsOneWidget);
    expect(find.text('Davet ödülüne 2 okutma kaldı'), findsOneWidget);
    expect(find.text('Stok bekleniyor'), findsOneWidget);
    expect(find.text('Astar Ustası'), findsOneWidget);
    expect(find.text('Toplam'), findsOneWidget);
  });
}
