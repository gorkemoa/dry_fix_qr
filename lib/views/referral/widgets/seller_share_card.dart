import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_theme.dart';
import '../../../core/responsive/size_tokens.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/dp_symbol.dart';
import '../../../models/referral_model.dart';
import '../../../viewmodels/referral_view_model.dart';

/// Satıcının ekibinden (davet ettiği ustalardan) kazandığı pay.
class SellerShareCard extends StatelessWidget {
  final SellerShare share;
  final VoidCallback? onTap;

  const SellerShareCard({super.key, required this.share, this.onTap});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: AppColors.gray,
      fontSize: SizeTokens.f12,
      height: 1.4,
    );

    return AppCard(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ekibimden kazandığım',
              style: TextStyle(
                color: AppColors.gray,
                fontSize: SizeTokens.f13,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: SizeTokens.p4),
            Row(
              children: [
                Text(
                  formatDp(share.totalEarned),
                  style: TextStyle(
                    color: AppColors.darkBlue,
                    fontSize: SizeTokens.f32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: SizeTokens.p4),
                DpSymbol(size: SizeTokens.p24, color: AppColors.darkBlue),
              ],
            ),
            SizedBox(height: SizeTokens.p4),
            Text(
              'Son 30 gün: ${formatDp(share.last30Days)} DP · '
              'Pay süren usta: ${share.activeInvitees}',
              style: TextStyle(
                color: AppColors.darkBlue,
                fontSize: SizeTokens.f13,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: SizeTokens.p8),
            Text(
              share.enabled ? share.info : 'Ekip payı şu an kapalı.',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ana ekrandaki kart. Yalnızca satıcı hesapta yerleştirilir; davet özetini
/// kendisi ister, pay bilgisi gelmezse yer kaplamaz.
class HomeSellerShare extends StatefulWidget {
  final VoidCallback onTap;

  const HomeSellerShare({super.key, required this.onTap});

  @override
  State<HomeSellerShare> createState() => _HomeSellerShareState();
}

class _HomeSellerShareState extends State<HomeSellerShare> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ReferralViewModel>().fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final share = context.watch<ReferralViewModel>().summary?.sellerShare;
    if (share == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SizeTokens.p24,
        SizeTokens.p20,
        SizeTokens.p24,
        0,
      ),
      child: SellerShareCard(share: share, onTap: widget.onTap),
    );
  }
}
