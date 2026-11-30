import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/responsive/size_tokens.dart';
import '../../../core/widgets/app_ui.dart';

/// Ödül yolu: kampanyanın her adımı bir durak. Yol oyun haritası gibi
/// satır satır kıvrılır; geçilen duraklar dolu, maskot sıradaki durakta
/// bekler, yolun sonunda ödül sandığı vardır.
class RewardPath extends StatelessWidget {
  /// Toplam durak (sonuncusu ödül sandığı).
  final int steps;

  /// Geçilen durak sayısı.
  final int done;

  /// Durakların altındaki isteğe bağlı yazılar (ay, grup adı).
  final List<String>? labels;
  final bool completed;

  const RewardPath({
    super.key,
    required this.steps,
    required this.done,
    this.labels,
    this.completed = false,
  });

  @override
  Widget build(BuildContext context) {
    final n = math.max(steps, 1);
    final hasLabels = labels != null && labels!.length == n;
    final dense = !hasLabels && n > 10;
    final perRow = math.min(hasLabels ? 3 : (dense ? 7 : 5), n);
    final rows = (n / perRow).ceil();
    final node = dense ? SizeTokens.p24 + SizeTokens.p2 : SizeTokens.p32;
    final big = dense ? SizeTokens.p40 : SizeTokens.p48;
    final rowGap = hasLabels
        ? SizeTokens.p80
        : (dense ? SizeTokens.p50 : SizeTokens.p64);
    final labelH = hasLabels ? SizeTokens.p20 : 0.0;
    final reached = completed ? n : done.clamp(0, n);
    // Maskot, sıradaki durağı gösteren büyütülmüş dairenin içinde durur.
    final current = dense ? SizeTokens.p40 + SizeTokens.p4 : SizeTokens.p56;
    final top = math.max(big, current) / 2;

    return LayoutBuilder(
      builder: (context, c) {
        final side = rows > 1 ? rowGap / 2 : big / 2;
        final usable = c.maxWidth - 2 * side;
        final dx = perRow > 1 ? usable / (perRow - 1) : 0.0;
        final centers = <Offset>[
          for (var i = 0; i < n; i++)
            () {
              final r = i ~/ perRow;
              final col = i % perRow;
              final cc = r.isEven ? col : perRow - 1 - col;
              return Offset(
                perRow > 1 ? side + cc * dx : c.maxWidth / 2,
                top + r * rowGap,
              );
            }(),
        ];
        final height =
            top + (rows - 1) * rowGap + math.max(big, current) / 2 + labelH;

        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _PathPainter(
                    centers: centers,
                    reached: reached,
                    radius: rowGap / 2,
                    midX: c.maxWidth / 2,
                    stroke: dense ? SizeTokens.p4 : SizeTokens.p6,
                  ),
                ),
              ),
              for (var i = 0; i < n; i++) ...[
                _positioned(
                  centers[i],
                  _nodeSize(i, reached, n, node, big, current),
                  _node(i, reached, n, node, big, current),
                ),
                if (hasLabels)
                  Positioned(
                    left: centers[i].dx - (dx > 0 ? dx : c.maxWidth) / 2,
                    width: dx > 0 ? dx : c.maxWidth,
                    top:
                        centers[i].dy +
                        math.max(big, current) / 2 +
                        SizeTokens.p2,
                    child: Text(
                      labels![i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: SizeTokens.f12,
                        height: 1.2,
                        fontWeight: i == reached
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: i < reached
                            ? AppColors.darkBlue
                            : (i == reached ? AppColors.blue : AppColors.gray),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  double _nodeSize(
    int i,
    int reached,
    int n,
    double node,
    double big,
    double current,
  ) {
    final isGoal = i == n - 1;
    if (isGoal) return i == reached && !completed ? current : big * 0.9;
    if (i == reached && !completed) return current;
    return node;
  }

  Widget _positioned(Offset c, double size, Widget child) => Positioned(
    left: c.dx - size / 2,
    top: c.dy - size / 2,
    width: size,
    height: size,
    child: child,
  );

  Widget _node(
    int i,
    int reached,
    int n,
    double node,
    double big,
    double current,
  ) {
    final isGoal = i == n - 1;
    if (isGoal) {
      // Son durak sıradaysa: hediyeyle sevinen maskot.
      if (i == reached && !completed) {
        return _MascotBubble(size: current, gift: true);
      }
      return _chest(big * 0.9, i < reached);
    }
    if (i == reached && !completed) {
      // "Buradasın" durağı: maskot dairenin içinde.
      return _MascotBubble(size: current);
    }
    if (i < reached) {
      return Container(
        decoration: const BoxDecoration(
          color: AppColors.blue,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, color: Colors.white, size: node * 0.6),
      );
    }
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.titleLight, width: 2),
      ),
      child: Text(
        '${i + 1}',
        style: TextStyle(
          color: AppColors.gray,
          fontSize: SizeTokens.f12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _chest(double size, bool opened) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: opened ? kSuccessDark : kWarnAmber,
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: [
        BoxShadow(
          color: (opened ? kSuccessDark : kWarnAmber).withValues(alpha: 0.35),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Icon(
      opened ? Icons.check_rounded : Icons.redeem_rounded,
      color: Colors.white,
      size: size * 0.55,
    ),
  );
}

class _PathPainter extends CustomPainter {
  final List<Offset> centers;
  final int reached;
  final double radius;
  final double midX;
  final double stroke;
  _PathPainter({
    required this.centers,
    required this.reached,
    required this.radius,
    required this.midX,
    required this.stroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final on = Paint()
      ..color = AppColors.blue
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final off = Paint()
      ..color = AppColors.titleLight
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i + 1 < centers.length; i++) {
      final a = centers[i];
      final b = centers[i + 1];
      final path = Path()..moveTo(a.dx, a.dy);
      if ((a.dy - b.dy).abs() < 0.5) {
        path.lineTo(b.dx, b.dy);
      } else {
        // Satır değişimi: yol kenardan yarım daire çizerek döner.
        path.arcToPoint(
          b,
          radius: Radius.elliptical(radius, (b.dy - a.dy).abs() / 2),
          clockwise: a.dx > midX,
        );
      }
      canvas.drawPath(path, i + 1 <= reached ? on : off);
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.reached != reached || old.centers.length != centers.length;
}

/// Sıradaki durak: içinde tabelasız maskot olan büyük daire.
class _MascotBubble extends StatelessWidget {
  final double size;

  /// Hediyeye bir adım kala: elinde hediye olan mutlu maskot.
  final bool gift;
  const _MascotBubble({required this.size, this.gift = false});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: gift ? kWarnAmber : AppColors.blue,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: (gift ? kWarnAmber : AppColors.blue).withValues(
                alpha: 0.3,
              ),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: EdgeInsets.all(size * 0.03),
        child: ClipOval(
          child: Transform.scale(
            scale: 1.12,
            alignment: const Alignment(0, 0.15),
            child: Image.asset(
              gift ? 'assets/mascot_gift.png' : 'assets/mascot_standing.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
