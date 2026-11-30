import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/responsive/size_tokens.dart';
import '../../../core/widgets/dp_symbol.dart';

class HomeHeader extends StatelessWidget {
  final String userName;
  final int tokenBalance;
  final int cartItemCount;
  final VoidCallback? onCartTap;
  final VoidCallback? onNotificationTap;

  /// Üst alanın zemin rengi (satıcı hesabında farklı).
  final Color color;

  /// Selamlamanın altında gösterilen hesap etiketi (ör. "Satıcı").
  final String? accountLabel;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.tokenBalance,
    this.cartItemCount = 0,
    this.onCartTap,
    this.onNotificationTap,
    this.color = AppColors.blue,
    this.accountLabel,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return "Günaydın";
    } else if (hour >= 12 && hour < 18) {
      return "İyi Günler";
    } else if (hour >= 18 && hour < 22) {
      return "İyi Akşamlar";
    } else {
      return "İyi Geceler";
    }
  }

  String get _firstName {
    final normalized = userName.trim();
    if (normalized.isEmpty) {
      return 'Kullanıcı';
    }

    return normalized.split(RegExp(r'\s+')).first;
  }

  double _getNameFontSize() {
    final baseFontSize = (SizeTokens.f24 + 4).toDouble();
    const maxCharacterCount = 7;
    final characterCount = _firstName.length;

    if (characterCount <= maxCharacterCount) {
      return baseFontSize;
    }

    return baseFontSize * (maxCharacterCount / characterCount);
  }

  @override
  Widget build(BuildContext context) {
    final firstName = _firstName;
    final nameFontSize = _getNameFontSize();

    return Container(
      width: double.infinity,
      color: color,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              SizeTokens.p24,
              SizeTokens.p10,
              SizeTokens.p24,
              SizeTokens.p100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Merhaba",
                            style: TextStyle(
                              fontSize: SizeTokens.f24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              firstName,
                              maxLines: 1,
                              overflow: TextOverflow.visible,
                              style: TextStyle(
                                fontSize: nameFontSize,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: -0.5,
                                height: 1,
                              ),
                            ),
                          ),
                          Text(
                            _greeting,
                            style: TextStyle(
                              fontSize: SizeTokens.f14,
                              // ignore: deprecated_member_use
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          if (accountLabel != null) ...[
                            SizedBox(height: SizeTokens.p8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: SizeTokens.p10,
                                vertical: SizeTokens.p4,
                              ),
                              decoration: BoxDecoration(
                                // ignore: deprecated_member_use
                                color: Colors.white.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(
                                  SizeTokens.r20,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.storefront_rounded,
                                    color: Colors.white,
                                    size: SizeTokens.p16,
                                  ),
                                  SizedBox(width: SizeTokens.p4),
                                  Text(
                                    accountLabel!,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: SizeTokens.f12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: SizeTokens.p12),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: SizeTokens.p48,
                          width: SizeTokens.p48,
                          decoration: BoxDecoration(
                            // ignore: deprecated_member_use
                            color: Colors.black.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            onPressed: onNotificationTap,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            left: 0,
            bottom: -SizeTokens.p97,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    'assets/mascot.png',
                    height: SizeTokens.p280,
                    fit: BoxFit.contain,
                  ),
                  Positioned(
                    top: SizeTokens.p145, // Aligned with the dark blue board
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "$tokenBalance",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: SizeTokens.f24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(width: SizeTokens.p4),
                        DpSymbol(size: SizeTokens.p24, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
