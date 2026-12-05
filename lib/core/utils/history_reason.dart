import 'package:flutter/material.dart';
import '../../app/app_theme.dart';

/// Hesap geçmişindeki bir hareketin ekranda nasıl görüneceği.
class HistoryReasonInfo {
  /// Liste satırındaki başlık.
  final String title;

  /// Detaydaki "İşlem Nedeni".
  final String reasonText;
  final IconData icon;
  final Color color;

  const HistoryReasonInfo({
    required this.title,
    required this.reasonText,
    required this.icon,
    required this.color,
  });
}

/// `campaign_reward` hareketlerinde tür, `note` başındaki metinden anlaşılır
/// (API dokümanı: 'Kampanya ödülü: …', 'Set kampanyası ödülü: …' vb.).
const _campaignPrefixes = <(String, String, IconData)>[
  ('Set kampanyası ödülü', 'Set Ödülü', Icons.grid_view_rounded),
  ('İlk kullanım ödülü', 'İlk Kullanım Ödülü', Icons.auto_awesome_rounded),
  ('Süreklilik bonusu', 'Sadakat Bonusu', Icons.local_fire_department_rounded),
  ('Çarpan kampanyası', 'Çarpan Bonusu', Icons.bolt_rounded),
  ('Kampanya ödülü', 'Hedef Ödülü', Icons.flag_rounded),
];

/// Not içindeki "Ön ek: Ad" kalıbından adı ayırır.
String? campaignNameFromNote(String note) {
  final i = note.indexOf(':');
  if (i < 0 || i == note.length - 1) return null;
  final name = note.substring(i + 1).trim();
  return name.isEmpty ? null : name;
}

HistoryReasonInfo historyReasonInfo(String reason, String note) {
  switch (reason) {
    case 'qr_scan':
      return const HistoryReasonInfo(
        title: 'QR Tarama',
        reasonText: 'QR Okuma',
        icon: Icons.qr_code_2_rounded,
        color: Color(0xFF6DB6FE),
      );
    case 'memory_match':
      return const HistoryReasonInfo(
        title: 'Memory Match',
        reasonText: 'Memory Match',
        icon: Icons.extension_rounded,
        color: Color(0xFF8E24AA),
      );
    case 'welcome_bonus':
      return const HistoryReasonInfo(
        title: 'Hoş Geldin Bonusu',
        reasonText: 'Hoş Geldin Bonusu',
        icon: Icons.card_giftcard_rounded,
        color: Color(0xFFFFB300),
      );
    case 'purchase':
      return HistoryReasonInfo(
        title: note.isNotEmpty ? note : 'Kazandıklarım',
        reasonText: 'Kazandıklarım',
        icon: Icons.shopping_bag_rounded,
        color: const Color(0xFFFE8B6D),
      );
    case 'referral_inviter':
      return const HistoryReasonInfo(
        title: 'Davet Ödülü',
        reasonText: 'Davet ödülü (davet ettiğin arkadaş)',
        icon: Icons.group_add_rounded,
        color: Color(0xFF22C55E),
      );
    case 'referral_invitee':
      return const HistoryReasonInfo(
        title: 'Davet Ödülü',
        reasonText: 'Davet ödülü (davetle katıldın)',
        icon: Icons.handshake_rounded,
        color: Color(0xFF22C55E),
      );
    case 'seller_share':
      return const HistoryReasonInfo(
        title: 'Ekip Payı',
        reasonText: 'Ekip payı (davet ettiğin usta)',
        icon: Icons.groups_rounded,
        color: Color(0xFF0D9488),
      );
    case 'badge_reward':
      return HistoryReasonInfo(
        title: 'Rozet Ödülü',
        reasonText: campaignNameFromNote(note) != null
            ? 'Rozet: ${campaignNameFromNote(note)}'
            : 'Rozet ödülü',
        icon: Icons.military_tech_rounded,
        color: const Color(0xFF465FFF),
      );
    case 'campaign_reward':
      for (final (prefix, title, icon) in _campaignPrefixes) {
        if (note.startsWith(prefix)) {
          return HistoryReasonInfo(
            title: title,
            reasonText: campaignNameFromNote(note) ?? title,
            icon: icon,
            color: const Color(0xFFF59E0B),
          );
        }
      }
      return HistoryReasonInfo(
        title: 'Kampanya Ödülü',
        reasonText: campaignNameFromNote(note) ?? 'Kampanya ödülü',
        icon: Icons.local_offer_rounded,
        color: const Color(0xFFF59E0B),
      );
    default:
      // Bilinmeyen tür: dokümana göre `note` gösterilir.
      return HistoryReasonInfo(
        title: note.isNotEmpty ? note : 'İşlem',
        reasonText: note.isNotEmpty ? note : 'Belirtilmedi',
        icon: Icons.receipt_long_rounded,
        color: AppColors.blue,
      );
  }
}
