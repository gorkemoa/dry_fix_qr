import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dry_fix_qr/core/utils/history_reason.dart';
import 'package:dry_fix_qr/core/responsive/size_config.dart';
import 'package:dry_fix_qr/models/history_model.dart' as model;
import 'package:dry_fix_qr/views/home/widgets/history_item.dart';
import '../tool/history_fixtures.dart';

void main() {
  test('product null olan qr ile geçmiş parse edilir (eskiden çöküyordu)', () {
    final r = model.HistoryResponse.fromJson(historyJson);
    expect(r.data.length, 10);
    expect(r.data.first.qr!.product, isNull);
  });

  test('yeni hareket türleri doğru başlık alır', () {
    String t(String reason, String note) => historyReasonInfo(reason, note).title;
    expect(t('campaign_reward', 'Çarpan kampanyası: Haftanın Ürünü (%50 ek)'), 'Çarpan Bonusu');
    expect(t('campaign_reward', 'Kampanya ödülü: Aylık Hedef'), 'Hedef Ödülü');
    expect(t('campaign_reward', 'Set kampanyası ödülü: Seri Tamamlama'), 'Set Ödülü');
    expect(t('campaign_reward', 'İlk kullanım ödülü: Su Yalıtımı'), 'İlk Kullanım Ödülü');
    expect(t('campaign_reward', 'Süreklilik bonusu: Sadakat Bonusu'), 'Sadakat Bonusu');
    expect(t('campaign_reward', 'Başka bir şey'), 'Kampanya Ödülü');
    expect(t('badge_reward', 'Rozet ödülü: Astar Ustası'), 'Rozet Ödülü');
    expect(t('referral_inviter', ''), 'Davet Ödülü');
    expect(t('referral_invitee', ''), 'Davet Ödülü');
    expect(t('some_future_reason', 'Yeni bir ödül türü'), 'Yeni bir ödül türü');
    expect(historyReasonInfo('campaign_reward', 'Kampanya ödülü: Aylık Hedef').reasonText, 'Aylık Hedef');
  });

  testWidgets('tüm satırlar hatasız çizilir ve açılır', (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final items = model.HistoryResponse.fromJson(historyJson).data;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) {
        SizeConfig.init(context); // uygulamada üst sayfa başlatır
        return Scaffold(body: ListView(children: [for (final i in items) HistoryItem(item: i)]));
      }),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Çarpan Bonusu'), findsOneWidget);
    await tester.tap(find.text('Çarpan Bonusu'));
    await tester.pumpAndSettle();
    expect(find.text('Haftanın Ürünü (%50 ek)'), findsOneWidget);
  });
}
