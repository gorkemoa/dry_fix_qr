// Geliştirme önizlemesi: QR başarı ekranını örnek kampanya ödülleriyle açar.
// Çalıştırma: flutter run -t tool/rewards_preview.dart -d <cihaz>
// Ağ, giriş veya gerçek QR gerektirmez.
import 'package:flutter/material.dart';
import 'package:dry_fix_qr/app/app_theme.dart';
import 'package:dry_fix_qr/models/qr_verify_response.dart';
import 'package:dry_fix_qr/views/qr_scanner/qr_success_view.dart';
import 'package:dry_fix_qr/core/network/api_client.dart';
import 'package:dry_fix_qr/core/network/api_result.dart';
import 'package:dry_fix_qr/models/referral_model.dart';
import 'package:dry_fix_qr/services/referral_service.dart';
import 'package:dry_fix_qr/viewmodels/referral_view_model.dart';
import 'package:dry_fix_qr/views/referral/referral_view.dart';
import 'package:provider/provider.dart';
import 'package:dry_fix_qr/models/campaign_models.dart';
import 'package:dry_fix_qr/services/campaign_service.dart';
import 'package:dry_fix_qr/viewmodels/campaigns_view_model.dart';
import 'package:dry_fix_qr/views/campaigns/campaigns_view.dart';
import 'campaign_fixtures.dart';
import 'gift_fixtures.dart';
import 'history_fixtures.dart';
import 'package:dry_fix_qr/models/history_model.dart' as hm;
import 'package:dry_fix_qr/views/home/widgets/history_item.dart';
import 'package:dry_fix_qr/services/gift_service.dart';
import 'package:dry_fix_qr/viewmodels/gift_view_model.dart';
import 'package:dry_fix_qr/views/gifts/gifts_view.dart';
import 'package:dry_fix_qr/models/badge_model.dart';
import 'package:dry_fix_qr/services/badge_service.dart';
import 'package:dry_fix_qr/viewmodels/badge_view_model.dart';
import 'package:dry_fix_qr/views/badges/badges_view.dart';
import 'package:dry_fix_qr/core/responsive/size_config.dart';

String _icon(String icon, String hex) =>
    'https://usta-d.dryfix.com.tr/api/v1/badge-icons/$icon/$hex.svg';

Map<String, dynamic> _badge(
  int id,
  String name,
  String desc,
  String icon,
  String hex, {
  bool earned = false,
  int reward = 60,
  int paid = 0,
  Map<String, dynamic>? progress,
  Map<String, dynamic>? gift,
}) => {
  'id': id,
  'code': 'b$id',
  'name': name,
  'description': desc,
  'image': null,
  'icon': icon,
  'icon_url': _icon(icon, hex),
  'icon_url_locked': _icon(icon, '9ca3af'),
  'color': '#$hex',
  'reward_tokens': reward,
  'gift': gift,
  'earned': earned,
  'earned_at': earned ? '2026-11-20T10:00:00+00:00' : null,
  'reward_paid': paid,
  'progress': progress,
};

final _badgesData = <String, dynamic>{
  'success': true,
  'total': 6,
  'earned_count': 3,
  'badges': [
    _badge(
      1,
      'İlk Adım',
      'İlk barkodunu okut',
      'star',
      'f59e0b',
      earned: true,
      reward: 30,
      paid: 30,
    ),
    _badge(
      2,
      'Sadık Usta',
      '3 ay üst üste okutma yap',
      'shield',
      '0094bf',
      earned: true,
      reward: 100,
      paid: 100,
    ),
    _badge(
      3,
      'Hızlı Eller',
      '72 saatte 5 ürün okut',
      'bolt',
      '22c55e',
      earned: true,
      reward: 50,
      paid: 50,
    ),
    _badge(
      4,
      'Astar Ustası',
      '30 günde 20 astar ürünü okut',
      'medal',
      '465fff',
      progress: {'current': 14, 'target': 20, 'percent': 70},
      gift: {'id': 101, 'name': 'Hediye Çizme', 'image': null},
    ),
    _badge(
      5,
      'Yalıtım Kralı',
      '50 su yalıtımı ürünü okut',
      'trophy',
      'ef4444',
      reward: 250,
      progress: {'current': 8, 'target': 50, 'percent': 16},
    ),
    _badge(
      6,
      'DryFix Elçisi',
      'Topluluğa özel katkı',
      'diamond',
      '8b5cf6',
      reward: 500,
    ),
  ],
};

class _FakeBadgeService extends BadgeService {
  _FakeBadgeService() : super(ApiClient());
  @override
  Future<ApiResult<BadgesResponse>> fetchBadges() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Success(BadgesResponse.fromJson(_badgesData));
  }
}

class _FakeCampaignService extends CampaignService {
  /// true: gerçekçi durum (aynı anda 3 aktif kampanya); false: tüm türler.
  final bool realistic;
  _FakeCampaignService({this.realistic = false}) : super(ApiClient());
  List<T> _pick<T>(List<T> all) => realistic ? all.take(1).toList() : all;
  Future<ApiResult<T>> _ok<T>(T v) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Success(v);
  }

  @override
  Future<ApiResult<List<CounterCampaign>>> fetchCounters() =>
      _ok(_pick(CampaignParsers.counters(counterJson)));
  @override
  Future<ApiResult<List<SetCampaign>>> fetchSets() =>
      _ok(realistic ? <SetCampaign>[] : CampaignParsers.sets(setJson));
  @override
  Future<ApiResult<List<FirstUseCampaign>>> fetchFirstUse() => _ok(
    realistic ? <FirstUseCampaign>[] : CampaignParsers.firstUse(firstUseJson),
  );
  @override
  Future<ApiResult<List<StreakCampaign>>> fetchStreaks() =>
      _ok(_pick(CampaignParsers.streaks(streakJson)));
  @override
  Future<ApiResult<List<MultiplierCampaign>>> fetchMultipliers() =>
      _ok(_pick(CampaignParsers.multipliers(multiplierJson)));
}

class _FakeGiftService extends GiftService {
  _FakeGiftService() : super(ApiClient());
  @override
  Future<ApiResult<List<GiftItem>>> fetchGifts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Success(GiftService.parseGifts(giftsJson));
  }
}

/// Ağa gitmeden örnek davet verisi döner.
class _FakeReferralService extends ReferralService {
  final Map<String, dynamic> data;
  _FakeReferralService(this.data) : super(ApiClient());

  @override
  Future<ApiResult<ReferralSummary>> fetchSummary() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Success(ReferralSummary.fromJson(data));
  }

  @override
  Future<ApiResult<ReferralApplyResult>> applyCode(String code) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (code == 'K7M2QX9P') {
      return Success(
        ReferralApplyResult.fromJson({
          'success': true,
          'result': 'applied',
          'message':
              'Davet kodu eklendi. İlk 5 ürününü okuttuğunda ödülünü kazanacaksın.',
        }),
      );
    }
    return const Failure('Davet kodu geçersiz.');
  }
}

final _referralFull = <String, dynamic>{
  'enabled': true,
  'code': 'K7M2QX9P',
  'share_text':
      'DryFix Usta uygulamasına katıl, K7M2QX9P davet kodumu gir, ürün okutunca ikimiz de DryPara kazanalım!',
  'rules': {
    'required_scans': 5,
    'inviter_reward': 500,
    'invitee_reward': 500,
    'inviter_gift': null,
    'invitee_gift': {'id': 101, 'name': 'Hediye Çizme', 'image': null},
    'max_invites': 20,
    'can_apply': false,
  },
  'referred_by': {
    'name': 'Ali U.',
    'status': 'pending',
    'scans': 2,
    'required': 5,
    'reward': 500,
    'earned': 0,
  },
  'stats': {'invited': 3, 'pending': 2, 'rewarded': 1, 'total_earned': 500},
  'invites': [
    {
      'id': 31,
      'name': 'Veli K.',
      'status': 'pending',
      'scans': 3,
      'required': 5,
      'reward': 500,
      'earned': 0,
    },
    {
      'id': 32,
      'name': 'Ayşe D.',
      'status': 'rewarded',
      'scans': 5,
      'required': 5,
      'reward': 500,
      'earned': 500,
    },
    {
      'id': 33,
      'name': 'Mehmet T.',
      'status': 'pending',
      'scans': 1,
      'required': 5,
      'reward': 500,
      'earned': 0,
    },
  ],
};

final _referralNew = <String, dynamic>{
  ..._referralFull,
  'rules': {...(_referralFull['rules'] as Map), 'can_apply': true},
  'referred_by': null,
  'stats': {'invited': 0, 'pending': 0, 'rewarded': 0, 'total_earned': 0},
  'invites': <dynamic>[],
};

Widget _referralPage(Map<String, dynamic> data) => ChangeNotifierProvider(
  create: (_) => ReferralViewModel(_FakeReferralService(data)),
  child: const ReferralView(),
);

void main() => runApp(const _PreviewApp());

const _gift = {
  'id': 12,
  'status': 'pending',
  'status_label': 'Bekliyor',
  'stock_waiting': false,
  'source': 'set',
  'source_name': 'Seri Tamamlama',
  'product': {
    'id': 101,
    'name': 'Hediye Çizme',
    'image': 'https://usta-d.dryfix.com.tr/uploads/g/cizme.png',
  },
};

const _base = {
  'success': true,
  'result': 'redeemed',
  'message': 'QR doğrulandı, token yüklendi',
  'earned': 10,
  'qr': {
    'id': 8812,
    'code': 'DFX-AB12-CD34',
    'token_value': 10,
    'status': 'used',
    'product_id': 7,
  },
  'product': {
    'id': 7,
    'category_id': 10,
    'name': 'POLİZO 20 kg',
    'image': 'https://usta-d.dryfix.com.tr/uploads/p/polizo.png',
    'price': null,
    'token_price': 0,
    'stock': 100,
    'is_active': true,
  },
};

final _scenarios = <String, Map<String, dynamic>>{
  'Gerçekçi 1: sadece QR': {..._base, 'balance': 1240},
  'Gerçekçi 2: QR + haftanın ürünü': {
    ..._base,
    'earned': 10,
    'balance': 1255,
    'multiplier_earned': [
      {
        'multiplier_campaign_id': 6,
        'name': 'Haftanın Ürünü',
        'base_tokens': 10,
        'bonus_tokens': 5,
      },
    ],
  },
  'Gerçekçi 3: QR + aylık hedef tamamlandı (uzun adlar)': {
    ..._base,
    'balance': 2265,
    'product': {
      ...(_base['product'] as Map<String, dynamic>),
      'name': 'DryFix POLİZO Poliüretan Esaslı Likit Su Yalıtım Membranı 20 kg',
    },
    'campaigns_earned': [
      {
        'campaign_id': 2,
        'name': 'Kasım Ayı Su Yalıtımı Ürünlerinde Büyük Hedef Kampanyası',
        'tier': 20,
        'reward_tokens': 1000,
        'gift': null,
      },
    ],
    'multiplier_earned': [
      {
        'multiplier_campaign_id': 6,
        'name': 'Haftanın Ürünü',
        'base_tokens': 10,
        'bonus_tokens': 5,
      },
    ],
  },
  'Gerçekçi 4: QR + yeni rozet ve hediye': {
    ..._base,
    'balance': 1310,
    'badges_earned': [
      {
        'id': 3,
        'code': 'astar_ustasi',
        'name': 'Astar Ustası',
        'icon': 'medal',
        'color': '#465fff',
        'reward_tokens': 60,
        'gift': {
          ..._gift,
          'source': 'badge',
          'source_name': 'Astar Ustası rozeti',
        },
      },
    ],
  },
  'Gerçekçi 5: QR + davet ödülüne 1 okutma kaldı': {
    ..._base,
    'balance': 140,
    'referral': {
      'status': 'pending',
      'scans': 4,
      'required': 5,
      'remaining': 1,
    },
  },
  'Gerçekçi 6: davet ödülü kazanıldı (stok bekliyor)': {
    ..._base,
    'balance': 650,
    'referral': {
      'status': 'rewarded',
      'earned': 500,
      'gift': {
        ..._gift,
        'id': 20,
        'stock_waiting': true,
        'source': 'referral',
        'source_name': 'Davet ödülü',
      },
    },
  },
  'Test: her ödül türü aynı anda (gerçekte olmaz)': {
    ..._base,
    'balance': 3475,
    'referral': {
      'status': 'pending',
      'scans': 3,
      'required': 5,
      'remaining': 2,
    },
    'badges_earned': [
      {
        'id': 3,
        'code': 'astar_ustasi',
        'name': 'Astar Ustası',
        'icon': 'medal',
        'color': '#465fff',
        'reward_tokens': 60,
        'gift': _gift,
      },
    ],
    'campaigns_earned': [
      {
        'campaign_id': 2,
        'name': 'Aylık Hedef',
        'tier': 20,
        'reward_tokens': 1000,
        'gift': null,
      },
    ],
    'set_campaigns_earned': [
      {
        'set_campaign_id': 3,
        'name': 'Seri Tamamlama',
        'reward_tokens': 400,
        'gift': _gift,
      },
    ],
    'first_use_earned': [
      {
        'first_use_campaign_id': 4,
        'name': 'İlk Kullanım Ödülü',
        'group_name': 'Su Yalıtımı',
        'reward_tokens': 500,
        'gift': null,
      },
    ],
    'streak_earned': [
      {
        'streak_campaign_id': 5,
        'name': 'Sadakat Bonusu',
        'reward_tokens': 1000,
        'gift': null,
      },
    ],
    'multiplier_earned': [
      {
        'multiplier_campaign_id': 6,
        'name': 'Haftanın Ürünü',
        'base_tokens': 10,
        'bonus_tokens': 5,
      },
    ],
  },
};

class _PreviewApp extends StatelessWidget {
  const _PreviewApp();

  @override
  Widget build(BuildContext context) {
    // Uygulamadaki main.dart gibi tüm ekran viewmodel'leri kökte (sahte servislerle).
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => GiftViewModel(_FakeGiftService()),
        ),
        ChangeNotifierProvider(
          create: (_) => BadgeViewModel(_FakeBadgeService()),
        ),
        ChangeNotifierProvider(
          create: (_) => CampaignsViewModel(_FakeCampaignService()),
        ),
        ChangeNotifierProvider(
          create: (_) => ReferralViewModel(_FakeReferralService(_referralFull)),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) {
            SizeConfig.init(context);
            return Scaffold(
              appBar: AppBar(title: const Text('Ödül önizleme')),
              body: ListView(
                children: [
                  ListTile(
                    title: const Text('Hesap geçmişi'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          backgroundColor: AppColors.background,
                          appBar: AppBar(title: const Text('Hesap geçmişi')),
                          body: ListView(
                            padding: const EdgeInsets.all(20),
                            children: [
                              for (final i in hm.HistoryResponse.fromJson(
                                historyJson,
                              ).data)
                                HistoryItem(item: i),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Hediyelerim'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => GiftViewModel(_FakeGiftService()),
                          child: const GiftsView(),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Kampanyalar (gerçekçi: 3 aktif)'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => CampaignsViewModel(
                            _FakeCampaignService(realistic: true),
                          ),
                          child: const CampaignsView(),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Test: tüm kampanya türleri'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) =>
                              CampaignsViewModel(_FakeCampaignService()),
                          child: const CampaignsView(),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Rozetlerim'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => BadgeViewModel(_FakeBadgeService()),
                          child: const BadgesView(),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Davet: dolu sayfa'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _referralPage(_referralFull),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Davet: yeni kullanıcı (kod gir)'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _referralPage(_referralNew),
                      ),
                    ),
                  ),
                  const Divider(),
                  for (final e in _scenarios.entries)
                    ListTile(
                      title: Text(e.key),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QrSuccessView(
                            response: QrVerifyResponse.fromJson(e.value),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
