import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../app/app_theme.dart';
import '../../../models/badge_model.dart';

/// Yuvarlak rozet madalyonu. Kazanılmışsa rozet renginde, değilse gri ve kilitli.
class BadgeMedallion extends StatelessWidget {
  final BadgeItem badge;
  final double size;

  const BadgeMedallion({super.key, required this.badge, this.size = 84});

  static Color colorOf(BadgeItem b) {
    final hex = (b.color ?? '').replaceAll('#', '');
    final v = hex.length == 6 ? int.tryParse(hex, radix: 16) : null;
    return v != null ? Color(0xFF000000 | v) : AppColors.blue;
  }

  static IconData iconOf(String name) => switch (name) {
    'ribbon' => Icons.workspace_premium_rounded,
    'star' => Icons.star_rounded,
    'trophy' => Icons.emoji_events_rounded,
    'shield' => Icons.shield_rounded,
    'crown' => Icons.diamond_outlined,
    'bolt' => Icons.bolt_rounded,
    'diamond' => Icons.diamond_rounded,
    _ => Icons.military_tech_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final earned = badge.earned;
    final color = earned ? colorOf(badge) : const Color(0xFFB8BFCC);
    final inner = size * 0.78;

    final fallback = Icon(
      iconOf(badge.icon),
      size: inner * 0.55,
      color: earned ? Colors.white : const Color(0xFF9CA3AF),
    );

    Widget art;
    if (badge.image != null) {
      art = ClipOval(
        child: ColorFiltered(
          colorFilter: earned
              ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
              : const ColorFilter.matrix(<double>[
                  0.33, 0.33, 0.33, 0, 0, //
                  0.33, 0.33, 0.33, 0, 0, //
                  0.33, 0.33, 0.33, 0, 0, //
                  0, 0, 0, 0.6, 0,
                ]),
          child: Image.network(
            badge.image!,
            width: inner,
            height: inner,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          ),
        ),
      );
    } else {
      final url = earned
          ? badge.iconUrl
          : (badge.iconUrlLocked ?? badge.iconUrl);
      art = url != null && url.isNotEmpty
          ? SvgPicture.network(
              url,
              width: inner * 0.92,
              height: inner * 0.92,
              placeholderBuilder: (_) => fallback,
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback;
    }

    // SVG kendi renkli zeminini getiriyorsa iç daire sade beyaz kalır;
    // yalnızca yedek ikon için renkli zemin çizilir.
    final usesFallbackBg =
        badge.image == null &&
        ((earned ? badge.iconUrl : (badge.iconUrlLocked ?? badge.iconUrl)) ??
                '')
            .isEmpty;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(size * 0.06),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: earned ? 1 : 0.55),
                  Color.lerp(color, Colors.white, 0.45)!,
                ],
              ),
              boxShadow: earned
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.18),
                        blurRadius: size * 0.12,
                        offset: Offset(0, size * 0.06),
                      ),
                    ]
                  : null,
            ),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: usesFallbackBg
                    ? (earned ? color : const Color(0xFFF1F3F7))
                    : Colors.white,
              ),
              child: art,
            ),
          ),
          if (!earned)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: size * 0.32,
                height: size * 0.32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.lock_rounded,
                  size: size * 0.17,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
