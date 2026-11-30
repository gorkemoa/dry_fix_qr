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
