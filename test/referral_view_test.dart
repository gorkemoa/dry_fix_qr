import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dry_fix_qr/core/network/api_client.dart';
import 'package:dry_fix_qr/core/network/api_result.dart';
import 'package:dry_fix_qr/models/referral_model.dart';
import 'package:dry_fix_qr/services/referral_service.dart';
import 'package:dry_fix_qr/viewmodels/referral_view_model.dart';
import 'package:dry_fix_qr/views/referral/referral_view.dart';

class _Fake extends ReferralService {
  String? lastCode;
  _Fake() : super(ApiClient());
  @override
  Future<ApiResult<ReferralSummary>> fetchSummary() async => Success(ReferralSummary.fromJson({
        'enabled': true, 'code': 'K7M2QX9P', 'share_text': 'x',
        'rules': {'required_scans': 5, 'inviter_reward': 500, 'invitee_reward': 500, 'max_invites': 20, 'can_apply': true},
        'stats': {'invited': 0, 'pending': 0, 'rewarded': 0, 'total_earned': 0},
        'invites': [],
      }));
  @override
  Future<ApiResult<ReferralApplyResult>> applyCode(String code) async {
    lastCode = code;
    if (code == 'GOOD1234') {
      return Success(ReferralApplyResult.fromJson({'success': true, 'result': 'applied', 'message': 'Davet kodu eklendi.'}));
    }
    return const Failure('Davet kodu geçersiz.');
  }
}

void main() {
  testWidgets('davet kodu: yanlışta hata, doğruda başarı mesajı', (tester) async {
    final fake = _Fake();
    await tester.pumpWidget(MaterialApp(
      home: ChangeNotifierProvider(create: (_) => ReferralViewModel(fake), child: const ReferralView()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('K7M2QX9P'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Henüz Davet Yok'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Henüz Davet Yok'), findsOneWidget);

    final field = find.byType(TextField);
    await tester.ensureVisible(field);
    await tester.enterText(field, 'bad1');
    await tester.ensureVisible(find.text('Uygula'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uygula'));
    await tester.pumpAndSettle();
    expect(fake.lastCode, 'BAD1');
    expect(find.text('Davet kodu geçersiz.'), findsOneWidget);

    await tester.enterText(field, 'good1234');
    await tester.pump();
    expect(find.text('Davet kodu geçersiz.'), findsNothing); // yazınca hata silinir
    await tester.ensureVisible(find.text('Uygula'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uygula'));
    await tester.pumpAndSettle();
    expect(fake.lastCode, 'GOOD1234');
    expect(find.text('Davet kodu eklendi.'), findsOneWidget); // snackbar
  });
}
