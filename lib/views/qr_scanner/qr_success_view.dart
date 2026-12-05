import 'package:dry_fix_qr/views/qr_scanner/qr_scanner_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/qr_verify_response.dart';
import '../../app/app_theme.dart';
import '../../core/responsive/size_config.dart';
import '../../core/responsive/size_tokens.dart';
import '../../core/utils/format_utils.dart';
import '../../core/widgets/app_ui.dart';
import '../../viewmodels/home_view_model.dart';
import '../../viewmodels/history_view_model.dart';
import '../../viewmodels/banner_view_model.dart';
import '../badges/badges_view.dart';
import '../gifts/gifts_view.dart';
import '../products/product_detail_view.dart';
import '../../models/product_model.dart';

/// QR okutma sonrası ekran.
///
/// Ana sayfadaki dil: mavi üst alan, maskot elindeki lacivert tabelada bu
/// okutmada kazanılan toplam DryPara'yı tutar ve beyaz panelin kenarından
/// başını uzatır. Altında tek kart: ne kazanıldığı satır satır, toplam ve
/// yeni bakiye. Düğmeler sabit; çok ödül gelirse yalnız orta alan kayar.
class QrSuccessView extends StatelessWidget {
  final QrVerifyResponse response;

  const QrSuccessView({super.key, required this.response});

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final r = response;
    final hasBonus = r.bonusTokens > 0 || r.gifts.isNotEmpty;
    final total = r.totalEarned;
    final referral = r.referral;
    final pendingReferral = referral != null && !referral.isRewarded
        ? referral
        : null;

    return Scaffold(
      backgroundColor: AppColors.blue,
      body: LayoutBuilder(
        builder: (context, c) {
          // Maskot ekran yüksekliğine göre ölçeklenir ki tipik okutma
          // kaydırmadan sığsın; çok ödül varsa küçülüp listeye yer açar.
          final rows =
              1 +
              r.multiplierEarned.length +
              r.campaignsEarned.length +
              r.setCampaignsEarned.length +
              r.firstUseEarned.length +
              r.streakEarned.length +
              r.badgesEarned.length +
              r.gifts.length +
              (referral != null ? 1 : 0);
          final mascotH = rows > 4
              ? (c.maxHeight * 0.23).clamp(150.0, 210.0)
              : rows > 2
              ? (c.maxHeight * 0.31).clamp(170.0, 270.0)
              : (c.maxHeight * 0.42).clamp(190.0, 370.0);

          return Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.only(top: SizeTokens.p12),
                  child: _Header(hasBonus: hasBonus, total: total),
                ),
              ),
              SizedBox(height: SizeTokens.p4),
              MascotBoard(height: mascotH, amount: total),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(SizeTokens.r32),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            SizeTokens.p20,
                            SizeTokens.p20,
                            SizeTokens.p20,
                            SizeTokens.p12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _EarningsCard(response: r, showTotal: hasBonus),
                              if (pendingReferral != null) ...[
                                SizedBox(height: SizeTokens.p12),
                                _ReferralProgress(referral: pendingReferral),
                              ],
                              if (r.product != null) ...[
                                SizedBox(height: SizeTokens.p12),
                                _ProductRow(product: r.product!),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const _BottomActions(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool hasBonus;
  final int total;
  const _Header({required this.hasBonus, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: SizeTokens.p24),
      child: Column(
        children: [
          Text(
            hasBonus ? 'Tebrikler !' : 'İşlem Başarılı !',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: SizeTokens.f32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: SizeTokens.p4),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Bu okutmada '),
                TextSpan(
                  text: '${formatDp(total)} DP',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const TextSpan(text: ' kazandın'),
              ],
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: SizeTokens.f16,
              color: Colors.white,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Kazanç kartı ─────────────────────────

class _Line {
  final IconData icon;
  final String title;
  final String? subtitle;
  final int tokens;
  final VoidCallback? onTap;
  const _Line(this.icon, this.title, this.tokens, {this.subtitle, this.onTap});
}

List<_Line> _breakdown(BuildContext context, QrVerifyResponse r) {
  void openBadges() => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const BadgesView()));
  return [
    _Line(
      Icons.qr_code_2_rounded,
      'QR okutma',
      r.earned ?? r.qr?.tokenValue ?? 0,
    ),
    for (final m in r.multiplierEarned)
      _Line(Icons.bolt_rounded, m.name, m.bonusTokens, subtitle: 'Ek DryPara'),
    for (final c in r.campaignsEarned)
      _Line(
        Icons.flag_outlined,
        c.name,
        c.rewardTokens,
        subtitle: c.tier > 0 ? 'Hedef · ${c.tier} barkod' : 'Hedef kampanyası',
      ),
    for (final s in r.setCampaignsEarned)
      _Line(
        Icons.grid_view_rounded,
        s.name,
        s.rewardTokens,
        subtitle: 'Set kampanyası',
      ),
    for (final f in r.firstUseEarned)
      _Line(
        Icons.auto_awesome_outlined,
        f.name,
        f.rewardTokens,
        subtitle: f.groupName.isNotEmpty
            ? 'İlk kullanım · ${f.groupName}'
            : 'İlk kullanım',
      ),
    for (final s in r.streakEarned)
      _Line(
        Icons.local_fire_department_outlined,
        s.name,
        s.rewardTokens,
        subtitle: 'Süreklilik',
      ),
    for (final b in r.badgesEarned)
      _Line(
        Icons.military_tech_outlined,
        b.name,
        b.rewardTokens,
        subtitle: 'Yeni rozet',
        onTap: openBadges,
      ),
    if (r.referral?.isRewarded == true)
      _Line(
        Icons.group_add_outlined,
        'Davet ödülü',
        r.referral!.earned,
        subtitle: 'Arkadaşını davet et',
      ),
  ];
}

class _EarningsCard extends StatelessWidget {
  final QrVerifyResponse response;
  final bool showTotal;
  const _EarningsCard({required this.response, required this.showTotal});

  @override
  Widget build(BuildContext context) {
    final r = response;
    final lines = _breakdown(context, r);
    final gifts = r.gifts;

    return AppCard(
      padding: EdgeInsets.fromLTRB(
        SizeTokens.p16,
        SizeTokens.p16,
        SizeTokens.p16,
        SizeTokens.p12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kazandıkların',
            style: TextStyle(
              color: AppColors.darkBlue,
              fontSize: SizeTokens.f16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: SizeTokens.p4),
          for (final l in lines) _EarnRow(line: l),
          for (final g in gifts) _GiftRow(gift: g),
          if (showTotal) ...[
            SizedBox(height: SizeTokens.p4),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Padding(
              padding: EdgeInsets.only(top: SizeTokens.p12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Toplam',
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: SizeTokens.f16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  AppDpAmount(
                    r.totalEarned,
                    color: kSuccessDark,
                    fontSize: SizeTokens.f24,
                  ),
                ],
              ),
            ),
          ],
          if (r.balance != null) ...[
            SizedBox(height: SizeTokens.p12),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: SizeTokens.p12,
                vertical: SizeTokens.p10,
              ),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(SizeTokens.r12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: SizeTokens.p18,
                    color: AppColors.gray,
                  ),
                  SizedBox(width: SizeTokens.p8),
                  Expanded(
                    child: Text(
                      'Yeni bakiyen',
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  AppDpAmount(
                    r.balance!,
                    plus: false,
                    fontSize: SizeTokens.f16,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tek ödül satırı: ikon, ad (tam görünür, gerekirse alt satıra iner),
/// türü ve yeşil miktar.
class _EarnRow extends StatelessWidget {
  final _Line line;
  const _EarnRow({required this.line});

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: SizeTokens.p8),
      child: Row(
        children: [
          AppIconTile(line.icon, tinted: AppColors.blue, size: SizeTokens.p32),
          SizedBox(width: SizeTokens.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.title,
                  style: TextStyle(
                    fontSize: SizeTokens.f14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkBlue,
                    height: 1.25,
                  ),
                ),
                if (line.subtitle != null)
                  Text(
                    line.subtitle!,
                    style: TextStyle(
                      fontSize: SizeTokens.f12,
                      color: AppColors.gray,
                      height: 1.3,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: SizeTokens.p8),
          AppDpAmount(
            line.tokens,
            color: kSuccessDark,
            fontSize: SizeTokens.f16,
          ),
          if (line.onTap != null) ...[
            SizedBox(width: SizeTokens.p4),
            Icon(
              Icons.chevron_right_rounded,
              size: SizeTokens.p18,
              color: AppColors.gray.withValues(alpha: 0.6),
            ),
          ],
        ],
      ),
    );
    if (line.onTap == null) return row;
    return InkWell(
      onTap: line.onTap,
      borderRadius: BorderRadius.circular(SizeTokens.r8),
      child: row,
    );
  }
}

/// Kazanılan hediye ürün satırı; dokununca Hediyelerim açılır.
class _GiftRow extends StatelessWidget {
  final GiftItem gift;
  const _GiftRow({required this.gift});

  @override
  Widget build(BuildContext context) {
    final image = gift.product?.image;
    final icon = AppIconTile(
      Icons.card_giftcard_rounded,
      tinted: kWarnAmber,
      size: SizeTokens.p32,
    );
    final status = gift.stockWaiting
        ? 'Stok bekleniyor'
        : (gift.statusLabel.isNotEmpty ? gift.statusLabel : 'Bekliyor');

    return InkWell(
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const GiftsView())),
      borderRadius: BorderRadius.circular(SizeTokens.r8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: SizeTokens.p8),
        child: Row(
          children: [
            image != null && image.isNotEmpty
                ? Container(
                    width: SizeTokens.p32,
                    height: SizeTokens.p32,
                    padding: EdgeInsets.all(SizeTokens.p2),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(SizeTokens.r8),
                    ),
                    child: Image.network(
                      image,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => icon,
                    ),
                  )
                : icon,
            SizedBox(width: SizeTokens.p12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gift.product?.name ?? 'Hediye ürün',
                    style: TextStyle(
                      fontSize: SizeTokens.f14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkBlue,
                      height: 1.25,
                    ),
                  ),
                  Text(
                    gift.sourceName.isNotEmpty
                        ? 'Hediye · ${gift.sourceName}'
                        : 'Hediye ürün',
                    style: TextStyle(
                      fontSize: SizeTokens.f12,
                      color: AppColors.gray,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: SizeTokens.p8),
            AppStatusChip(
              label: status,
              color: gift.stockWaiting ? kWarnAmber : AppColors.blue,
            ),
            SizedBox(width: SizeTokens.p4),
            Icon(
              Icons.chevron_right_rounded,
              size: SizeTokens.p18,
              color: AppColors.gray.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferralProgress extends StatelessWidget {
  final ReferralScanStatus referral;
  const _ReferralProgress({required this.referral});

  @override
  Widget build(BuildContext context) {
    final r = referral;
    return AppCard(
      padding: EdgeInsets.all(SizeTokens.p12),
      child: Row(
        children: [
          AppIconTile(
            Icons.group_add_outlined,
            tinted: AppColors.blue,
            size: SizeTokens.p32,
          ),
          SizedBox(width: SizeTokens.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.remaining > 0
                            ? 'Davet ödülüne ${r.remaining} okutma kaldı'
                            : 'Davet ödülün yolda',
                        style: TextStyle(
                          fontSize: SizeTokens.f14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    ),
                    SizedBox(width: SizeTokens.p8),
                    Text(
                      '${r.scans}/${r.required}',
                      style: TextStyle(
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blue,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeTokens.p8),
                AppProgressBar(
                  value: r.required > 0 ? r.scans / r.required : 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatefulWidget {
  final ProductVerifyDetail product;
  const _ProductRow({required this.product});

  @override
  State<_ProductRow> createState() => _ProductRowState();
}

class _ProductRowState extends State<_ProductRow> {
  late String _image = widget.product.image;

  @override
  void initState() {
    super.initState();
    // Okutma cevabında görsel boş ya da tam adres değilse, ürün
    // kaydındaki görsel kullanılır.
    if (!_image.startsWith('http')) _loadImage();
  }

  Future<void> _loadImage() async {
    final products = context.read<BannerViewModel?>();
    final full = await products?.fetchProductById(widget.product.id);
    if (!mounted || full == null) return;
    setState(() => _image = full.image);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return AppCard(
      padding: EdgeInsets.all(SizeTokens.p12),
      onTap: () {
        final productModel = ProductModel(
          id: product.id,
          categoryId: 0,
          name: product.name,
          description: '',
          image: _image,
          price: product.price,
          tokenPrice: product.tokenPrice,
          stock: product.stock,
          isActive: product.isActive,
          canBuy: true,
          createdAt: '',
          updatedAt: '',
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailView(product: productModel),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: SizeTokens.p40,
            height: SizeTokens.p40,
            padding: EdgeInsets.all(SizeTokens.p4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(SizeTokens.r10),
            ),
            child: Image.network(
              _image,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                Icons.format_paint_outlined,
                color: AppColors.gray,
                size: SizeTokens.p20,
              ),
            ),
          ),
          SizedBox(width: SizeTokens.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Okutulan ürün',
                  style: TextStyle(
                    fontSize: SizeTokens.f12,
                    color: AppColors.gray,
                  ),
                ),
                Text(
                  product.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkBlue,
                    fontSize: SizeTokens.f14,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.gray.withValues(alpha: 0.6),
            size: SizeTokens.p20,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Alt düğmeler ─────────────────────────

class _BottomActions extends StatelessWidget {
  const _BottomActions();

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SizeTokens.r24),
    );
    final textStyle = TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: SizeTokens.f16,
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: SizeTokens.p12),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            SizeTokens.p20,
            SizeTokens.p12,
            SizeTokens.p20,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: SizeTokens.p50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const QrScannerView(),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.qr_code_scanner_rounded,
                      size: SizeTokens.p20,
                    ),
                    label: Text('Tekrar Tara', style: textStyle),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF94B9F0),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: shape,
                    ),
                  ),
                ),
              ),
              SizedBox(width: SizeTokens.p12),
              Expanded(
                child: SizedBox(
                  height: SizeTokens.p50,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<HomeViewModel>().init();
                      context.read<HistoryViewModel>().fetchHistory();
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: shape,
                    ),
                    child: Text('Ana Sayfa', style: textStyle),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
