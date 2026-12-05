import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../core/responsive/size_config.dart';
import '../../core/responsive/size_tokens.dart';
import '../../core/utils/format_utils.dart';
import '../../core/widgets/app_ui.dart';
import '../../models/badge_model.dart';
import '../../viewmodels/badge_view_model.dart';
import 'badge_detail_view.dart';
import 'widgets/badge_medallion.dart';
import 'widgets/badge_product_image.dart';

/// Rozet vitrini: kazanılanlar renkli, kalanlar gri + ilerleme.
class BadgesView extends StatefulWidget {
  const BadgesView({super.key});

  @override
  State<BadgesView> createState() => _BadgesViewState();
}

class _BadgesViewState extends State<BadgesView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BadgeViewModel>().fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final vm = context.watch<BadgeViewModel>();
    final data = vm.data;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appSecondaryBar(context, 'Rozetlerim'),
      body: Builder(
        builder: (context) {
          if (data == null && vm.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.darkBlue),
            );
          }
          if (data == null) {
            return AppErrorState(
              message: vm.errorMessage ?? 'Rozetler yüklenemedi.',
              onRetry: vm.fetch,
            );
          }
          if (data.badges.isEmpty) {
            return const Center(
              child: AppEmptyState(
                icon: Icons.military_tech_outlined,
                title: 'Henüz Rozet Yok',
                message: 'Yeni rozetler eklendiğinde burada görünecek.',
              ),
            );
          }
          final earned = data.earned;
          final locked = [...data.locked]
            ..sort(
              (a, b) => (b.progress?.fraction ?? -1).compareTo(
                a.progress?.fraction ?? -1,
              ),
            );

          return RefreshIndicator(
            color: AppColors.darkBlue,
            onRefresh: vm.fetch,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.all(SizeTokens.p24),
              children: [
                _SummaryCard(data: data),
                if (earned.isNotEmpty) ...[
                  SizedBox(height: SizeTokens.p32),
                  AppSectionHeader('Kazandıkların (${earned.length})'),
                  AppCard(
                    padding: EdgeInsets.symmetric(
                      vertical: SizeTokens.p16,
                      horizontal: SizeTokens.p8,
                    ),
                    child: Wrap(
                      runSpacing: SizeTokens.p16,
                      children: [
                        for (final b in earned)
                          FractionallySizedBox(
                            widthFactor: 1 / 3,
                            child: _EarnedTile(badge: b),
                          ),
                      ],
                    ),
                  ),
                ],
                if (locked.isNotEmpty) ...[
                  SizedBox(height: SizeTokens.p32),
                  AppSectionHeader('Sıradaki Rozetler (${locked.length})'),
                  for (final b in locked) _LockedCard(badge: b),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final BadgesResponse data;
  const _SummaryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final total = data.total == 0 ? data.badges.length : data.total;
    final white70 = AppColors.white.withValues(alpha: 0.8);
    return AppGradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rozet Koleksiyonun',
            style: TextStyle(
              color: white70,
              fontSize: SizeTokens.f13,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: SizeTokens.p8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${data.earnedCount}',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: SizeTokens.f32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' / $total rozet',
                style: TextStyle(
                  color: white70,
                  fontSize: SizeTokens.f16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: SizeTokens.p12),
          AppProgressBar(
            value: total > 0 ? data.earnedCount / total : 0,
            color: AppColors.white,
            trackColor: AppColors.white.withValues(alpha: 0.25),
          ),
          if (data.totalRewardPaid > 0) ...[
            SizedBox(height: SizeTokens.p12),
            Text(
              'Rozetlerden +${formatDp(data.totalRewardPaid)} DP kazandın',
              style: TextStyle(
                color: white70,
                fontSize: SizeTokens.f13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

void _openDetail(BuildContext context, BadgeItem b) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => BadgeDetailView(badge: b)));
}

class _EarnedTile extends StatelessWidget {
  final BadgeItem badge;
  const _EarnedTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(SizeTokens.r12),
      onTap: () => _openDetail(context, badge),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: SizeTokens.p4),
        child: Column(
          children: [
            Hero(
              tag: 'badge-${badge.id}',
              child: BadgeMedallion(badge: badge, size: SizeTokens.p68),
            ),
            SizedBox(height: SizeTokens.p8),
            Text(
              badge.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.darkBlue,
                fontSize: SizeTokens.f13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockedCard extends StatelessWidget {
  final BadgeItem badge;
  const _LockedCard({required this.badge});

  @override
  Widget build(BuildContext context) {
    final p = badge.progress;
    final product = badge.rule?.targetProduct;
    return AppCard(
      margin: EdgeInsets.only(bottom: SizeTokens.p12),
      onTap: () => _openDetail(context, badge),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'badge-${badge.id}',
            child: BadgeMedallion(badge: badge, size: SizeTokens.p56),
          ),
          SizedBox(width: SizeTokens.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            badge.name,
                            style: TextStyle(
                              color: AppColors.darkBlue,
                              fontSize: SizeTokens.f16,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),
                          if (badge.description.isNotEmpty) ...[
                            SizedBox(height: SizeTokens.p2),
                            Text(
                              badge.description,
                              style: TextStyle(
                                color: AppColors.gray,
                                fontSize: SizeTokens.f12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (badge.rewardTokens > 0) ...[
                      SizedBox(width: SizeTokens.p8),
                      AppRewardPill(amount: badge.rewardTokens),
                    ],
                  ],
                ),
                if (p != null) ...[
                  SizedBox(height: SizeTokens.p10),
                  Row(
                    children: [
                      Expanded(child: AppProgressBar(value: p.fraction)),
                      SizedBox(width: SizeTokens.p8),
                      Text(
                        '${p.current}/${p.target}',
                        style: TextStyle(
                          color: AppColors.blue,
                          fontSize: SizeTokens.f12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
                if (product != null) ...[
                  SizedBox(height: SizeTokens.p10),
                  Row(
                    children: [
                      BadgeProductImage(
                        url: product.image,
                        size: SizeTokens.p32,
                      ),
                      SizedBox(width: SizeTokens.p8),
                      Expanded(
                        child: Text(
                          product.name,
                          style: TextStyle(
                            color: AppColors.darkBlue,
                            fontSize: SizeTokens.f12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (badge.gift != null) ...[
                  SizedBox(height: SizeTokens.p10),
                  AppInfoStrip(
                    icon: Icons.card_giftcard_rounded,
                    color: kWarnAmber,
                    text: badge.gift!.name,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
