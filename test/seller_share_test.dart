import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dry_fix_qr/core/network/api_client.dart';
import 'package:dry_fix_qr/core/network/api_result.dart';
import 'package:dry_fix_qr/core/utils/history_reason.dart';
import 'package:dry_fix_qr/models/referral_model.dart';
import 'package:dry_fix_qr/services/referral_service.dart';
import 'package:dry_fix_qr/viewmodels/referral_view_model.dart';
import 'package:dry_fix_qr/views/referral/referral_view.dart';

Map<String, dynamic> _json({Object? sellerShare, List<Object?> shares = const []}) => {
  'enabled': true,
  'code': 'K7M2QX9P',
  'share_text': 'x',
  'rules': {'required_scans': 5, 'inviter_reward': 500, 'invitee_reward': 500, 'max_invites': 20, 'can_apply': false},
  'stats': {'invited': shares.length, 'pending': shares.length, 'rewarded': 0, 'total_earned': 0},
  'seller_share': sellerShare,
  'invites': [
    for (var i = 0; i < shares.length; i++)
      {'id': i, 'name': 'Usta $i', 'status': 'pending', 'scans': 1, 'required': 5, 'share': shares[i]},
  ],
};

const _seller = {'enabled': true, 'percent': 40, 'months': 6, 'total_earned': 1840, 'last_30_days': 620, 'active_invitees': 4};

class _Fake extends ReferralService {
  final Map<String, dynamic> json;
  _Fake(this.json) : super(ApiClient());
  @override
  Future<ApiResult<ReferralSummary>> fetchSummary() async => Success(ReferralSummary.fromJson(json));
}

void main() {
  test('usta cevabında pay alanları null kalır', () {
    final s = ReferralSummary.fromJson(_json(shares: [null]));
    expect(s.sellerShare, isNull);
    expect(s.invites.single.share, isNull);
  });

  test('satıcı payı ayrıştırılır', () {
    final s = ReferralSummary.fromJson(_json(sellerShare: _seller, shares: [
      {'percent': 50.0, 'until': '2027-12-04T15:00:00+00:00', 'active': true, 'earned': 310},
    ]));
    expect(s.sellerShare!.totalEarned, 1840);
    expect(s.sellerShare!.info, contains('6 ay boyunca %40 pay'));
    expect('${s.invites.single.share!.percent}', '50');
    expect(s.invites.single.share!.until!.year, 2027);
  });

  test('seller_share hareketi Ekip Payı olarak görünür', () {
    expect(historyReasonInfo('seller_share', 'Ekip payı: Ali Y. okutması (%50) #17').title, 'Ekip Payı');
  });

  testWidgets('davet ekranı kazanç kartını ve pay satırlarını gösterir', (tester) async {
    tester.view.physicalSize = const Size(1206, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final fake = _Fake(_json(sellerShare: _seller, shares: [
      {'percent': 50, 'until': '2027-12-04T12:00:00+00:00', 'active': true, 'earned': 310},
      {'percent': 25, 'until': '2025-01-01T12:00:00+00:00', 'active': false, 'earned': 90},
      null,
    ]));
    await tester.pumpWidget(MaterialApp(
      home: ChangeNotifierProvider(create: (_) => ReferralViewModel(fake), child: const ReferralView()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Ekibimden kazandığım'), findsOneWidget);
    expect(find.text('1.840'), findsOneWidget);
    expect(find.text('%50 pay · Bitiş: 04.12.2027 · 310 DP'), findsOneWidget);
    expect(find.text('%25 pay · Süre doldu · 90 DP'), findsOneWidget);
    expect(find.textContaining(' pay · '), findsNWidgets(2));
  });
}
