import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dry_fix_qr/core/network/api_client.dart';
import 'package:dry_fix_qr/core/network/api_result.dart';
import 'package:dry_fix_qr/models/campaign_models.dart';
import 'package:dry_fix_qr/services/campaign_service.dart';
import 'package:dry_fix_qr/viewmodels/campaigns_view_model.dart';
import 'package:dry_fix_qr/views/campaigns/campaigns_view.dart';
import 'package:dry_fix_qr/views/campaigns/widgets/campaign_cards.dart';
import '../tool/campaign_fixtures.dart';

class _Fake extends CampaignService {
  final bool failSets;
  _Fake({this.failSets = false}) : super(ApiClient());
  @override
  Future<ApiResult<List<CounterCampaign>>> fetchCounters() async => Success(CampaignParsers.counters(counterJson));
  @override
  Future<ApiResult<List<SetCampaign>>> fetchSets() async =>
      failSets ? const Failure('Too Many Attempts.') : Success(CampaignParsers.sets(setJson));
  @override
  Future<ApiResult<List<FirstUseCampaign>>> fetchFirstUse() async => Success(CampaignParsers.firstUse(firstUseJson));
  @override
  Future<ApiResult<List<StreakCampaign>>> fetchStreaks() async => Success(CampaignParsers.streaks(streakJson));
  @override
  Future<ApiResult<List<MultiplierCampaign>>> fetchMultipliers() async => Success(CampaignParsers.multipliers(multiplierJson));
}

void main() {
  test('5 kampanya türü ve varyasyonları parse edilir', () {
    final c = CampaignParsers.counters(counterJson);
    expect(c.first.periodType, 'month');
    expect(c.first.nextTier!.rewardTokens, 1000);
    expect(c.last.windowHours, 72);
    final s = CampaignParsers.sets(setJson);
    expect(s.first.groups!.length, 3);
    expect(s.last.groups, isNull);
    expect(s.last.totalTarget, 10);
    expect(CampaignParsers.firstUse(firstUseJson).single.groups.map((g) => g.status), contains('unavailable'));
    expect(CampaignParsers.streaks(streakJson).single.periods.last.isCurrent, isTrue);
    final m = CampaignParsers.multipliers(multiplierJson);
    expect(m.last.isRegional, isTrue);
    expect(m.last.eligible, isFalse);
    expect(m.last.endsAt, isNull);
  });

  testWidgets('sayfa tüm kartlarla çizilir, filtre çalışır, bir uç düşse de diğerleri görünür', (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final vm = CampaignsViewModel(_Fake(failSets: true));
    await tester.pumpWidget(MaterialApp(
      home: ChangeNotifierProvider.value(value: vm, child: const CampaignsView()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tümü (6)'), findsOneWidget); // set ucu düştü: 2 sayaç + 1 ilk kullanım + 1 süreklilik + 2 çarpan
    expect(find.text('Seri Tamamlama'), findsNothing);
    expect(find.text('Aylık Hedef'), findsOneWidget);
    expect(find.text('6 barkod daha okut'), findsWidgets);

    final chips = find.byType(ListView).last; // ilki sayfa, sonuncusu filtreler
    await tester.dragUntilVisible(find.text('Ek DryPara (2)'), chips, const Offset(-150, 0));
    await tester.ensureVisible(find.text('Ek DryPara (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ek DryPara (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(CounterCampaignCard), findsNothing);
    // Adres düğmesi bölgesel kampanyanın ayrıntılarında.
    await tester.tap(find.text('Sadece İzmir için geçerli'));
    await tester.pumpAndSettle();
    expect(find.text('Adreslerimi düzenle'), findsOneWidget);
  });
}
