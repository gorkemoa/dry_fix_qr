import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dry_fix_qr/core/network/api_client.dart';
import 'package:dry_fix_qr/core/network/api_result.dart';
import 'package:dry_fix_qr/models/badge_model.dart';
import 'package:dry_fix_qr/services/badge_service.dart';
import 'package:dry_fix_qr/viewmodels/badge_view_model.dart';
import 'package:dry_fix_qr/views/badges/badges_view.dart';
import 'package:dry_fix_qr/views/badges/badge_detail_view.dart';

final sample = {
  'success': true, 'total': 2, 'earned_count': 1,
  'badges': [
    {'id': 3, 'code': 'astar_ustasi', 'name': 'Astar Ustası', 'description': '30 günde 20 astar ürünü okut',
     'image': null, 'icon': 'medal', 'color': '#465fff', 'reward_tokens': 60,
     'gift': {'id': 101, 'name': 'Hediye Çizme', 'image': null},
     'earned': false, 'earned_at': null, 'reward_paid': 0, 'progress': {'current': 14, 'target': 20, 'percent': 70}},
    {'id': 1, 'code': 'ilk_adim', 'name': 'İlk Adım', 'description': 'İlk barkodunu okut',
     'image': null, 'icon': 'star', 'color': '#22c55e', 'reward_tokens': 60, 'gift': null,
     'earned': true, 'earned_at': '2026-11-20T10:00:00+00:00', 'reward_paid': 30, 'progress': null},
  ],
};

class _Fake extends BadgeService {
  _Fake() : super(ApiClient());
  @override
  Future<ApiResult<BadgesResponse>> fetchBadges() async => Success(BadgesResponse.fromJson(sample));
}

void main() {
  test('rozet cevabı parse edilir', () {
    final r = BadgesResponse.fromJson(sample);
    expect(r.earned.single.name, 'İlk Adım');
    expect(r.locked.single.progress!.fraction, closeTo(0.7, 0.001));
    expect(r.locked.single.gift!.name, 'Hediye Çizme');
    expect(r.totalRewardPaid, 30);
  });

  test('kural metni kapsama göre üretilir', () {
    String? text(Map<String, dynamic> rule) => BadgeRule.fromJson(rule).summary;
    final product = {'id': 7, 'name': 'A Ürünü', 'image': null};

    expect(
      text({'type': 'scan_count', 'scope': 'product', 'count': 500, 'days': 0, 'product': product}),
      'A Ürünü ürününden 500 kez okut',
    );
    expect(
      text({'type': 'scan_count', 'scope': 'category', 'count': 20, 'days': 30,
            'category': {'id': 10, 'name': 'Astar'}}),
      'Astar kategorisinden 20 ürün okut (30 gün içinde)',
    );
    expect(text({'type': 'scan_count', 'scope': 'all', 'count': 10}), '10 ürün okut');
    expect(text({'type': 'scan_count', 'scope': 'product', 'count': 3, 'product': null}), '3 ürün okut');
    expect(text({'type': 'manual', 'scope': null, 'count': 0}), isNull);
    expect(BadgesResponse.fromJson(sample).badges.first.rule, isNull);
  });

  testWidgets('tek ürün rozetinde ürün kartta ve detayda görünür', (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final badge = BadgeItem.fromJson({
      ...(sample['badges'] as List).first as Map<String, dynamic>,
      'rule': {'type': 'scan_count', 'scope': 'product', 'count': 500, 'days': 0,
               'product': {'id': 7, 'name': 'A Ürünü', 'image': null}, 'category': null},
    });
    await tester.pumpWidget(MaterialApp(home: BadgeDetailView(badge: badge)));
    await tester.pumpAndSettle();
    expect(find.text('Nasıl kazanılır'), findsOneWidget);
    expect(find.text('A Ürünü ürününden 500 kez okut'), findsOneWidget);
  });

  testWidgets('vitrin ve detay sayfası çizilir', (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: ChangeNotifierProvider(create: (_) => BadgeViewModel(_Fake()), child: const BadgesView()),
    ));
    await tester.pumpAndSettle();
    expect(find.text(' / 2 rozet'), findsOneWidget);
    expect(find.text('14/20'), findsOneWidget);

    await tester.tap(find.text('Astar Ustası'));
    await tester.pumpAndSettle();
    expect(find.byType(BadgeDetailView), findsOneWidget);
    expect(find.text('Rozete 6 barkod kaldı'), findsOneWidget);
  });
}
