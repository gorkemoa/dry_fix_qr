import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../responsive/size_tokens.dart';
import '../utils/format_utils.dart';
import 'dp_symbol.dart';

/// Uygulamanın mevcut ekranlarından (Profil, Kazandıklarım, Hesap geçmişi)
/// çıkarılmış ortak parçalar. Yeni sayfalar bunları kullanır ki görünüm
/// uygulamanın geri kalanıyla aynı olsun.

/// Başarı yeşili (QR başarı ekranındaki "+10" ile aynı).
const kSuccessGreen = Color(0xFF22C55E);

/// Beyaz zeminde okunur koyu yeşil (miktar yazıları).
const kSuccessDark = Color(0xFF15803D);
const kWarnAmber = Color(0xFFD97706);

/// İkincil sayfa üst çubuğu: lacivert zemin, ortada beyaz kalın başlık.
PreferredSizeWidget appSecondaryBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
  Color color = AppColors.darkBlue,
}) {
  return AppBar(
    backgroundColor: color,
    surfaceTintColor: color,
    elevation: 0,
    centerTitle: true,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.white,
      ),
      onPressed: () => Navigator.of(context).maybePop(),
    ),
    title: Text(
      title,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    actions: actions,
  );
}

/// Bölüm başlığı (Profil > "Hesap İşlemleri" ile aynı).
class AppSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const AppSectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: SizeTokens.p4, bottom: SizeTokens.p12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.darkBlue,
                fontSize: SizeTokens.f16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Beyaz, yumuşak gölgeli kart (Profil menü kartı ile aynı).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(SizeTokens.r20);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding ?? EdgeInsets.all(SizeTokens.p16),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Lacivert → mavi degrade vurgu kartı (Profil > bakiye kartı ile aynı).
class AppGradientCard extends StatelessWidget {
  final Widget child;
  final IconData? decorIcon;
  const AppGradientCard({super.key, required this.child, this.decorIcon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(SizeTokens.p24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkBlue, AppColors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(SizeTokens.r24),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (decorIcon != null)
            Positioned(
              right: -SizeTokens.p20,
              bottom: -SizeTokens.p20,
              child: Icon(
                decorIcon,
                size: SizeTokens.p100,
                color: AppColors.white.withValues(alpha: 0.1),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Kare ikon kutusu (Profil menü satırındaki ikon ile aynı).
/// [tinted] verilirse zemin o rengin açık tonu, ikon o renk olur.
class AppIconTile extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final Color? background;
  final Color? tinted;
  final double? size;
  const AppIconTile(
    this.icon, {
    super.key,
    this.color,
    this.background,
    this.tinted,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final box = size ?? SizeTokens.p40;
    return Container(
      width: box,
      height: box,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
            tinted?.withValues(alpha: 0.1) ??
            background ??
            AppColors.background,
        borderRadius: BorderRadius.circular(SizeTokens.r12),
      ),
      child: Icon(
        icon,
        color: tinted ?? color ?? AppColors.darkBlue.withValues(alpha: 0.8),
        size: box * 0.5,
      ),
    );
  }
}

/// Kazanılacak/kazanılan ödül etiketi: yeşil zeminde "+1.000 DP".
/// [caption] verilirse altında küçük gri açıklama ("sıradaki", "her grup").
class AppRewardPill extends StatelessWidget {
  final int? amount;
  final String? text;
  final String? caption;
  final bool muted;
  const AppRewardPill({
    super.key,
    this.amount,
    this.text,
    this.caption,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = muted ? AppColors.gray : kSuccessDark;
    final size = SizeTokens.f14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: SizeTokens.p10,
            vertical: SizeTokens.p6,
          ),
          decoration: BoxDecoration(
            color: (muted ? AppColors.gray : kSuccessGreen).withValues(
              alpha: 0.12,
            ),
            borderRadius: BorderRadius.circular(SizeTokens.r10),
          ),
          child: text != null
              ? Text(
                  text!,
                  style: TextStyle(
                    color: fg,
                    fontSize: size,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : AppDpAmount(amount ?? 0, color: fg, fontSize: size),
        ),
        if (caption != null) ...[
          SizedBox(height: SizeTokens.p4),
          Text(
            caption!,
            textAlign: TextAlign.end,
            style: TextStyle(color: AppColors.gray, fontSize: SizeTokens.f11),
          ),
        ],
      ],
    );
  }
}

/// İnce, açık mavi zeminli bilgi satırı (hediye, uyarı, not).
class AppInfoStrip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Widget? leading;
  const AppInfoStrip({
    super.key,
    required this.icon,
    required this.text,
    this.color = AppColors.blue,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: SizeTokens.p12,
        vertical: SizeTokens.p10,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(SizeTokens.r12),
      ),
      child: Row(
        children: [
          leading ?? Icon(icon, size: SizeTokens.p18, color: color),
          SizedBox(width: SizeTokens.p8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: SizeTokens.f13,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Uygulamadaki seçim çipi (Kazandıklarım filtreleriyle aynı).
class AppFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.darkBlue,
      backgroundColor: AppColors.white,
      side: BorderSide(
        color: selected ? AppColors.darkBlue : AppColors.titleLight,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SizeTokens.r20),
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.white : AppColors.darkBlue,
        fontSize: SizeTokens.f13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// İnce ilerleme çubuğu.
class AppProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final Color? trackColor;
  const AppProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.blue,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(SizeTokens.r8),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: SizeTokens.p6,
        backgroundColor: trackColor ?? AppColors.titleLight,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

/// Durum etiketi (Kazandıklarım > durum satırı ile aynı renk mantığı).
class AppStatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const AppStatusChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeTokens.p8,
        vertical: SizeTokens.p4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(SizeTokens.r8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: SizeTokens.p14, color: color),
            SizedBox(width: SizeTokens.p4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: SizeTokens.f12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// "+500 DP" yazımı.
class AppDpAmount extends StatelessWidget {
  final int amount;
  final double? fontSize;
  final Color color;
  final bool plus;
  const AppDpAmount(
    this.amount, {
    super.key,
    this.fontSize,
    this.color = AppColors.darkBlue,
    this.plus = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = fontSize ?? SizeTokens.f14;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${plus ? '+' : ''}${_fmt(amount)}',
          style: TextStyle(
            color: color,
            fontSize: size,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(width: SizeTokens.p4),
        DpSymbol(size: size * 1.1, color: color),
      ],
    );
  }

  static String _fmt(int v) {
    final s = v.abs().toString();
    final b = StringBuffer(v < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }
}

/// Boş durum (Kazandıklarım > "Bulunamadı" ile aynı).
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(SizeTokens.p32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(SizeTokens.p24),
            decoration: BoxDecoration(
              color: AppColors.darkBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(SizeTokens.r32),
            ),
            child: Icon(
              icon,
              color: AppColors.darkBlue.withValues(alpha: 0.2),
              size: SizeTokens.p48,
            ),
          ),
          SizedBox(height: SizeTokens.p20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.darkBlue,
              fontSize: SizeTokens.f18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: SizeTokens.p8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.gray,
              fontSize: SizeTokens.f14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Hata durumu (Kazandıklarım > "Bir Sorun Oluştu" ile aynı).
class AppErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const AppErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(SizeTokens.p32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(SizeTokens.p24),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: SizeTokens.p48,
              ),
            ),
            SizedBox(height: SizeTokens.p24),
            Text(
              'Bir Sorun Oluştu',
              style: TextStyle(
                color: AppColors.darkBlue,
                fontSize: SizeTokens.f18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: SizeTokens.p8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.gray, fontSize: SizeTokens.f14),
            ),
            SizedBox(height: SizeTokens.p32),
            SizedBox(
              width: double.infinity,
              height: SizeTokens.p50,
              child: ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SizeTokens.r12),
                  ),
                ),
                child: Text(
                  'Tekrar Dene',
                  style: TextStyle(
                    fontSize: SizeTokens.f16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uygulamanın ana düğmesi (Giriş / QR başarı ekranındaki gibi).
class AppPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final Color background;
  const AppPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.background = AppColors.darkBlue,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: SizeTokens.p50,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SizeTokens.r24),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: SizeTokens.p20),
                    SizedBox(width: SizeTokens.p8),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: SizeTokens.f16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ───────────────────────── Maskot ─────────────────────────

/// Maskot görselinde (1512x1881) lacivert tabelanın konumu.
const _mascotBoardTop = 0.476;
const _mascotBoardBottom = 0.651;
const _mascotBoardCenterX = 0.483;
const _mascotBoardWidth =
    0.70; // tabelanın yazı sığacak genişliği (görsel genişliğine oran)
const _mascotAspect = 1512 / 1881;

/// Ana sayfadaki maskot (uygulamanın yüzü); bacakları panelin arkasında kalır, lacivert
/// tabelada toplam kazanç yazar. Açılışta panelden yukarı süzülür.
class MascotBoard extends StatelessWidget {
  final double height;
  final int amount;
  const MascotBoard({super.key, required this.height, required this.amount});

  @override
  Widget build(BuildContext context) {
    final width = height * _mascotAspect;
    final visibleH = height * (_mascotBoardBottom + 0.003);
    final boardH = height * (_mascotBoardBottom - _mascotBoardTop);
    final boardW = width * _mascotBoardWidth;

    return SizedBox(
      height: visibleH,
      width: double.infinity,
      child: ClipRect(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1, end: 0),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutBack,
          builder: (_, v, child) => Transform.translate(
            offset: Offset(0, visibleH * 0.35 * v),
            child: child,
          ),
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: height,
            maxHeight: height,
            minWidth: width,
            maxWidth: width,
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                children: [
                  Image.asset(
                    'assets/mascot.png',
                    width: width,
                    height: height,
                    fit: BoxFit.contain,
                  ),
                  // Görseldeki tabelanın ortasında düz renkli bir yama var;
                  // tabela rengiyle, üstü yumuşak geçişli bir katmanla örtülür.
                  Positioned(
                    left: width * 0.016,
                    width: width * 0.933,
                    top: height * 0.530,
                    height: height * (_mascotBoardBottom - 0.530) - 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(height * 0.05),
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x0000224F),
                            Color(0xFF00224F),
                            Color(0xFF00224F),
                          ],
                          stops: [0, 0.22, 1],
                        ),
                      ),
                    ),
                  ),
                  // Tabela yazısı: tabelanın tam ortasında (eller yazının iki yanında kalır).
                  Positioned(
                    left: width * _mascotBoardCenterX - boardW / 2,
                    width: boardW,
                    top: height * _mascotBoardTop + boardH * 0.18,
                    height: boardH * 0.64,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: amount.toDouble()),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '+${formatDp(v.round())}',
                              style: TextStyle(
                                color: kSuccessGreen,
                                fontSize: boardH * 0.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                height: 1,
                              ),
                            ),
                            SizedBox(width: SizeTokens.p4),
                            DpSymbol(size: boardH * 0.45, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
