import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/responsive/size_tokens.dart';
import '../../badges/badges_view.dart';
import '../../campaigns/campaigns_view.dart';
import '../../gifts/gifts_view.dart';
import '../../referral/referral_view.dart';

/// Anasayfada banner'ın üstünde duran yatay "Ödüllerim" kartı.
class RewardsBar extends StatelessWidget {
  /// Satıcının anasayfasında zaten "Usta Davet Et" kutusu olduğu için
  /// orada davet düğmesi gizlenir.
  final bool showInvite;

  const RewardsBar({super.key, this.showInvite = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(SizeTokens.r20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      // Dokunma efektinin görünmesi için kendi Material'ı.
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeTokens.p8,
            vertical: SizeTokens.p8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _item(
                context,
                Icons.local_offer_outlined,
                'Kampanyalar',
                const Color(0xFFF28C28),
                const CampaignsView(),
              ),
              _item(
                context,
                Icons.military_tech_outlined,
                'Rozetlerim',
                const Color(0xFFE0A100),
                const BadgesView(),
              ),
              _item(
                context,
                Icons.card_giftcard_outlined,
                'Hediyelerim',
                const Color(0xFFE0467C),
                const GiftsView(),
              ),
              if (showInvite)
                _item(
                  context,
                  Icons.group_add_outlined,
                  'Davet Et',
                  const Color(0xFF22A55A),
                  const ReferralView(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    Color accent,
    Widget page,
  ) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(SizeTokens.r12),
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: SizeTokens.p8),
          child: Column(
            children: [
              CircleAvatar(
                radius: SizeTokens.p20,
                backgroundColor: accent.withValues(alpha: 0.12),
                child: Icon(icon, color: accent, size: SizeTokens.p24),
              ),
              SizedBox(height: SizeTokens.p8),
              // Dar ekranda etiket kesilmesin, gerekirse küçülsün.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: SizeTokens.f11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkBlue,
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
