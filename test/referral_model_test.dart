import 'package:flutter_test/flutter_test.dart';
import 'package:dry_fix_qr/models/referral_model.dart';
import 'package:dry_fix_qr/models/user_model.dart';

void main() {
  test('davet özeti parse edilir', () {
    final s = ReferralSummary.fromJson({
      'success': true, 'enabled': true, 'code': 'K7M2QX9P', 'share_text': 'katıl',
      'rules': {'required_scans': 5, 'inviter_reward': 500, 'invitee_reward': 500, 'inviter_gift': null,
        'invitee_gift': {'id': 101, 'name': 'Hediye Çizme', 'image': 'x'}, 'max_invites': 20, 'can_apply': true},
      'referred_by': null,
      'stats': {'invited': 2, 'pending': 1, 'rewarded': 1, 'total_earned': 500},
      'invites': [{'id': 31, 'name': 'Veli K.', 'status': 'pending', 'scans': 3, 'required': 5, 'reward': 500, 'earned': 0}],
    });
    expect(s.code, 'K7M2QX9P');
    expect(s.rules.inviteeGift!.name, 'Hediye Çizme');
    expect(s.rules.canApply, isTrue);
    expect(s.invites.single.scans, 3);
    expect(s.stats.totalEarned, 500);
  });

  test('kayıt isteği davet kodunu büyük harfe çevirir, boşsa göndermez', () {
    RegisterRequest r(String? c) => RegisterRequest(name: 'a', email: '', phone: '+90', password: 'p', passwordConfirmation: 'p', referralCode: c);
    expect(r(' k7m2 ').toJson()['referral_code'], 'K7M2');
    expect(r('').toJson().containsKey('referral_code'), isFalse);
    expect(r(null).toJson().containsKey('referral_code'), isFalse);
  });

  test('kayıt cevabındaki davet sonucu', () {
    final a = AuthResponse.fromJson({'success': true, 'token': 't', 'user': {'id': 1, 'name': 'A', 'token_balance': 0},
      'referral': {'applied': false, 'result': 'invalid_code', 'message': 'Davet kodu geçersiz.'}});
    expect(a.referral!.applied, isFalse);
    expect(a.referral!.message, 'Davet kodu geçersiz.');
  });
}
