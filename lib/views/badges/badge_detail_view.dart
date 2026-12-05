import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../core/responsive/size_config.dart';
import '../../core/responsive/size_tokens.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_ui.dart';
import '../../models/badge_model.dart';
import '../../viewmodels/banner_view_model.dart';
import '../products/product_detail_view.dart';
import 'widgets/badge_medallion.dart';
import 'widgets/badge_product_image.dart';

/// Tek rozetin detay sayfası.
class BadgeDetailView extends StatelessWidget {
  final BadgeItem badge;
  const BadgeDetailView({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final b = badge;
    final p = b.progress;
    final ruleText = b.rule?.summary;
    final product = b.rule?.targetProduct;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appSecondaryBar(context, 'Rozet Detayı'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.all(SizeTokens.p24),
        children: [
          AppCard(
            padding: EdgeInsets.all(SizeTokens.p24),
            child: Column(
              children: [
                Hero(
                  tag: 'badge-${b.id}',
                  child: BadgeMedallion(badge: b, size: SizeTokens.p120),
                ),
                SizedBox(height: SizeTokens.p16),
                Text(
                  b.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.darkBlue,
                    fontSize: SizeTokens.f24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (b.description.isNotEmpty) ...[
                  SizedBox(height: SizeTokens.p8),
                  Text(
                    b.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.gray,
                      fontSize: SizeTokens.f14,
                      height: 1.4,
                    ),
                  ),
                ],
                SizedBox(height: SizeTokens.p16),
                b.earned
                    ? const AppStatusChip(
                        label: 'Kazanıldı',
                        color: Colors.green,
                        icon: Icons.check_circle_rounded,
                      )
                    : const AppStatusChip(
                        label: 'Henüz kazanılmadı',
                        color: AppColors.gray,
                        icon: Icons.lock_rounded,
                      ),
              ],
            ),
          ),
          if (ruleText != null) ...[
            SizedBox(height: SizeTokens.p32),
            const AppSectionHeader('Nasıl kazanılır'),
            AppCard(
              onTap: product == null
                  ? null
                  : () => _openProduct(context, product.id),
              child: Row(
                children: [
                  product == null
                      ? const AppIconTile(Icons.qr_code_scanner_rounded)
                      : BadgeProductImage(
                          url: product.image,
                          size: SizeTokens.p56,
                        ),
                  SizedBox(width: SizeTokens.p12),
                  Expanded(
                    child: Text(
                      ruleText,
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (product != null)
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.gray,
                    ),
                ],
              ),
            ),
          ],
          if (!b.earned && p != null) ...[
            SizedBox(height: SizeTokens.p32),
            const AppSectionHeader('İlerlemen'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${p.current}',
                        style: TextStyle(
                          color: AppColors.darkBlue,
                          fontSize: SizeTokens.f32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ' / ${p.target} barkod',
                        style: TextStyle(
                          color: AppColors.gray,
                          fontSize: SizeTokens.f14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '%${p.percent}',
                        style: TextStyle(
                          color: AppColors.blue,
                          fontSize: SizeTokens.f14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: SizeTokens.p12),
                  AppProgressBar(value: p.fraction),
                  SizedBox(height: SizeTokens.p8),
                  Text(
                    'Rozete ${(p.target - p.current).clamp(0, p.target)} barkod kaldı',
                    style: TextStyle(
                      color: AppColors.gray,
                      fontSize: SizeTokens.f13,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: SizeTokens.p32),
          const AppSectionHeader('Ödül'),
          AppCard(
            padding: EdgeInsets.symmetric(
              horizontal: SizeTokens.p16,
              vertical: SizeTokens.p4,
            ),
            child: Column(
              children: [
                _Row(
                  icon: Icons.account_balance_wallet_outlined,
                  title: b.earned
                      ? 'Hesabına yüklenen'
                      : 'Kazanınca yüklenecek',
                  trailing: AppDpAmount(
                    b.earned && b.rewardPaid > 0
                        ? b.rewardPaid
                        : b.rewardTokens,
                  ),
                ),
                if (b.gift != null) ...[
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  _Row(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Hediye ürün',
                    trailing: Flexible(
                      child: Text(
                        b.gift!.name,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: AppColors.darkBlue,
                          fontSize: SizeTokens.f14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
                if (b.earned && (b.earnedAt ?? '').isNotEmpty) ...[
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  _Row(
                    icon: Icons.event_available_outlined,
                    title: 'Kazanma tarihi',
                    trailing: Text(
                      DateFormatter.toTurkish(b.earnedAt!),
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: SizeTokens.f13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!b.earned && p == null) ...[
            SizedBox(height: SizeTokens.p16),
            Text(
              'Bu rozet özel başarılar için DryFix ekibi tarafından verilir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.gray, fontSize: SizeTokens.f13),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openProduct(BuildContext context, int productId) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final product = await context.read<BannerViewModel>().fetchProductById(
      productId,
    );
    // Kullanıcı bu arada sayfadan çıktıysa hiçbir şey yapma.
    if (!context.mounted) return;
    if (product == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ürün sayfası açılamadı.')),
      );
      return;
    }
    navigator.push(
      MaterialPageRoute(builder: (_) => ProductDetailView(product: product)),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;
  const _Row({required this.icon, required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeTokens.p12),
      child: Row(
        children: [
          AppIconTile(icon),
          SizedBox(width: SizeTokens.p12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.darkBlue,
                fontSize: SizeTokens.f14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
