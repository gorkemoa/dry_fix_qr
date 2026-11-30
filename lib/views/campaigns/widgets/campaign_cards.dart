import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/responsive/size_tokens.dart';
import '../../../core/utils/account_type.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../models/campaign_models.dart';
import '../../../models/qr_verify_response.dart' show GiftProduct;
import '../../profile/addresses_view.dart';
import '../../qr_scanner/qr_scanner_view.dart';
import 'reward_path.dart';

// ───────────────────────── Ortak ─────────────────────────

String timeLeft(DateTime? end) {
  if (end == null) return 'Süresiz';
  final d = end.difference(DateTime.now());
  if (d.isNegative) return 'Sona erdi';
  if (d.inDays >= 1) return '${d.inDays} gün kaldı';
  if (d.inHours >= 1) return '${d.inHours} saat kaldı';
  return '${d.inMinutes.clamp(1, 59)} dk kaldı';
}

String bonusLabel(MultiplierCampaign c) => c.bonusType == 'percent'
    ? '+%${c.bonusValue}'
    : '+${formatDp(c.bonusValue)} DP';

TextStyle _body() => TextStyle(
  color: AppColors.darkBlue,
  fontSize: SizeTokens.f14,
  fontWeight: FontWeight.w600,
);
TextStyle _caption() =>
    TextStyle(color: AppColors.gray, fontSize: SizeTokens.f12, height: 1.35);

/// Bir kampanyanın kartta ve üst alanda gösterilen özeti: ne kadar ilerledin,
/// şimdi ne yapmalısın, ne kazanacaksın.
class CampaignSummary {
  final String name;
  final String typeLabel;
  final IconData icon;
  final DateTime? endsAt;
  final bool completed;
  final bool eligible;

  /// Düz ilerleme (0-1) veya parçalı ilerleme ([segments] adet, [segDone] dolu).
  final double fraction;
  final int? segments;
  final int segDone;
  final String progressLabel;

  /// Ölçülebilir bir ilerleme var mı (yoksa çubuk gösterilmez).
  final bool hasProgress;

  /// "6 barkod daha okut" gibi tek cümlelik yönlendirme.
  final String? action;
  final int rewardTokens;
  final String? rewardCaption;
  final GiftProduct? gift;

  /// Ödül yolundaki durak sayısı ve geçilenler. Verilmezse parçalı ilerleme
  /// ya da 10 duraklık oran kullanılır.
  final int? stepCount;
  final int? stepDone;
  final List<String>? stepLabels;

  const CampaignSummary({
    required this.name,
    required this.typeLabel,
    required this.icon,
    required this.endsAt,
    required this.fraction,
    required this.progressLabel,
    this.completed = false,
    this.eligible = true,
    this.hasProgress = true,
    this.segments,
    this.segDone = 0,
    this.action,
    this.rewardTokens = 0,
    this.rewardCaption,
    this.gift,
    this.stepCount,
    this.stepDone,
    this.stepLabels,
  });

  int get pathSteps => stepCount ?? segments ?? 10;
  int get pathDone =>
      stepDone ?? (segments != null ? segDone : (fraction * 10).floor());

  /// Üst alanda "en yakın ödül" olarak gösterilebilir mi?
  bool get isCandidate => !completed && eligible && rewardTokens > 0;
}

CampaignSummary summarizeCounter(CounterCampaign c) {
  final next = c.nextTier;
  final goal = next?.count ?? c.target;
  final left = (goal - c.current).clamp(0, goal);
  final (label, icon) = switch (c.periodType) {
    'month' => ('Aylık hedef', Icons.calendar_month_outlined),
    'sliding' => (
      c.windowHours != null ? 'Son ${c.windowHours} saat' : 'Hızlı görev',
      Icons.timer_outlined,
    ),
    _ => ('Hedef', Icons.flag_outlined),
  };
  return CampaignSummary(
    name: c.name,
    typeLabel: label,
    icon: icon,
    endsAt: c.endsAt,
    completed: c.completed,
    eligible: c.eligible,
    fraction: c.completed ? 1 : (goal > 0 ? c.current / goal : c.percent / 100),
    progressLabel: '${c.current}/$goal',
    action: c.completed
        ? null
        : (!c.eligible
              ? 'Bu kampanyaya şu an katılamıyorsun'
              : '$left barkod daha okut'),
    rewardTokens: next?.rewardTokens ?? 0,
    gift: next?.gift,
    stepCount: goal > 0 && goal <= 25 ? goal : null,
    stepDone: goal > 0 && goal <= 25 ? c.current : null,
  );
}

CampaignSummary summarizeSet(SetCampaign c) {
  final groups = c.groups ?? const <SetGroup>[];
  final listMode = c.groupMode == 'list' && groups.isNotEmpty;
  if (listMode) {
    final done = groups.where((g) => g.done).length;
    final missing = groups.where((g) => !g.done).map((g) => g.name).toList();
    final ordered = [
      ...groups.where((g) => g.done).map((g) => g.name),
      ...missing,
    ];
    return CampaignSummary(
      name: c.name,
      typeLabel: 'Seri tamamla',
      icon: Icons.grid_view_rounded,
      endsAt: c.endsAt,
      completed: c.completed,
      fraction: groups.isEmpty ? 0 : done / groups.length,
      segments: groups.length,
      segDone: done,
      progressLabel: '$done/${groups.length} grup',
      action: c.completed || missing.isEmpty
          ? null
          : 'Kalan: ${missing.join(', ')}',
      rewardTokens: c.rewardTokens,
      gift: c.gift,
      stepLabels: ordered,
    );
  }
  final groupLeft = (c.minGroups - c.groupsDone).clamp(0, c.minGroups);
  final scanLeft = (c.totalTarget - c.totalCurrent).clamp(0, c.totalTarget);
  return CampaignSummary(
    name: c.name,
    typeLabel: 'Karma sepet',
    icon: Icons.shopping_basket_outlined,
    endsAt: c.endsAt,
    completed: c.completed,
    fraction: c.totalTarget > 0
        ? c.totalCurrent / c.totalTarget
        : (c.minGroups > 0 ? c.groupsDone / c.minGroups : 0),
    progressLabel: c.totalTarget > 0
        ? '${c.totalCurrent}/${c.totalTarget}'
        : '${c.groupsDone}/${c.minGroups} grup',
    action: c.completed
        ? null
        : (groupLeft > 0
              ? '$groupLeft farklı gruptan daha okut'
              : '$scanLeft barkod daha okut'),
    rewardTokens: c.rewardTokens,
    gift: c.gift,
    stepCount: c.totalTarget > 0 && c.totalTarget <= 25 ? c.totalTarget : null,
    stepDone: c.totalTarget > 0 && c.totalTarget <= 25 ? c.totalCurrent : null,
  );
}

CampaignSummary summarizeFirstUse(FirstUseCampaign c) {
  final inProgress = c.groups.where((g) => g.status == 'progress').toList();
  final String action;
  if (inProgress.isNotEmpty) {
    final g = inProgress.first;
    action =
        '${g.name}: ${(g.required - g.count).clamp(0, g.required)} barkod daha okut';
  } else {
    action = 'Yeni bir gruptan ${c.requiredCount} barkod okut';
  }
  final full = c.maxGroups > 0 && c.groupsRewarded >= c.maxGroups;
  final g0 = inProgress.isNotEmpty ? inProgress.first : null;
  return CampaignSummary(
    name: c.name,
    typeLabel: 'İlk kullanım',
    icon: Icons.auto_awesome_outlined,
    endsAt: c.endsAt,
    completed: full,
    fraction: c.maxGroups > 0 ? c.groupsRewarded / c.maxGroups : 0,
    segments: c.maxGroups > 0 ? c.maxGroups : null,
    segDone: c.groupsRewarded,
    hasProgress: c.maxGroups > 0,
    progressLabel: c.maxGroups > 0
        ? '${c.groupsRewarded}/${c.maxGroups} grup'
        : '${c.groupsRewarded} grup',
    action: full ? null : action,
    rewardTokens: c.rewardTokens,
    rewardCaption: 'her yeni grup',
    gift: c.gift,
    stepCount: g0?.required ?? c.requiredCount,
    stepDone: g0?.count ?? 0,
  );
}

CampaignSummary summarizeStreak(StreakCampaign c) {
  final unit = c.periodUnit == 'week' ? 'hafta' : 'ay';
  StreakPeriod? current;
  for (final p in c.periods) {
    if (p.isCurrent) current = p;
  }
  String? action;
  if (!c.completed && current != null) {
    final left = (current.target - current.count).clamp(0, current.target);
    action = left > 0
        ? 'Bu $unit $left barkod daha okut'
        : 'Bu $unit tamam, seriyi sürdür';
  }
  return CampaignSummary(
    name: c.name,
    typeLabel: 'Süreklilik',
    icon: Icons.local_fire_department_outlined,
    endsAt: c.endsAt,
    completed: c.completed,
    fraction: c.periodsRequired > 0 ? c.streak / c.periodsRequired : 0,
    segments: c.periodsRequired > 0 ? c.periodsRequired : null,
    segDone: c.streak,
    progressLabel: '${c.streak}/${c.periodsRequired} $unit',
    action: action,
    rewardTokens: c.rewardTokens,
    gift: c.gift,
    stepLabels: c.periods.length == c.periodsRequired
        ? [for (final p in c.periods) _periodLabel(p, c.periodUnit)]
        : null,
  );
}

// ───────────────────────── Kart ─────────────────────────

/// Kampanya kartı; uygulamanın "Kazandıklarım" kartıyla aynı dil: beyaz,
/// ince gri çerçeve, üstte başlık + "Detaylar" düğmesi, çizgiyle ayrılmış gövde.
class CampaignCard extends StatefulWidget {
  final CampaignSummary summary;
  final String description;
  final List<Widget> details;
  const CampaignCard({
    super.key,
    required this.summary,
    required this.description,
    required this.details,
  });

  @override
  State<CampaignCard> createState() => _CampaignCardState();
}

class _CampaignCardState extends State<CampaignCard> {
  void _showDetails() {
    final s = widget.summary;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SizeTokens.r24),
        ),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            SizeTokens.p24,
            SizeTokens.p24,
            SizeTokens.p24,
            SizeTokens.p16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.name,
                style: TextStyle(
                  color: AppColors.darkBlue,
                  fontSize: SizeTokens.f20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.description.isNotEmpty) ...[
                SizedBox(height: SizeTokens.p8),
                Text(
                  widget.description,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: SizeTokens.f14,
                    height: 1.4,
                  ),
                ),
              ],
              ...widget.details,
              SizedBox(height: SizeTokens.p8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final meta = [
      if (!_sameText(s.typeLabel, s.name)) s.typeLabel,
      if (!s.completed) timeLeft(s.endsAt),
    ].join(' · ');
    final hasDetails =
        widget.description.isNotEmpty || widget.details.isNotEmpty;
    final treasure = Colors.orange.shade800;

    return Opacity(
      opacity: s.eligible ? 1 : 0.6,
      child: AppCard(
        margin: EdgeInsets.only(bottom: SizeTokens.p16),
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
                        s.name,
                        style: TextStyle(
                          color: AppColors.darkBlue,
                          fontSize: SizeTokens.f18,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      if (meta.isNotEmpty) ...[
                        SizedBox(height: SizeTokens.p4),
                        Text(meta, style: _meta()),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: SizeTokens.p12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (s.rewardTokens > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.redeem_rounded,
                            size: SizeTokens.p18,
                            color: treasure,
                          ),
                          SizedBox(width: SizeTokens.p4),
                          AppDpAmount(
                            s.rewardTokens,
                            fontSize: SizeTokens.f18,
                            color: treasure,
                          ),
                        ],
                      ),
                    if (s.rewardCaption != null)
                      Text(s.rewardCaption!, style: _meta()),
                    if (s.gift != null)
                      Text(
                        '+ ${s.gift!.name}',
                        style: TextStyle(
                          color: treasure,
                          fontSize: SizeTokens.f12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            SizedBox(height: SizeTokens.p20),
            RewardPath(
              steps: s.pathSteps,
              done: s.pathDone,
              labels: s.stepLabels,
              completed: s.completed,
            ),
            SizedBox(height: SizeTokens.p16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.completed
                        ? 'Tamamlandı, ödülün yüklendi'
                        : (s.action ?? ''),
                    style: TextStyle(
                      color: s.completed
                          ? kSuccessDark
                          : (s.eligible ? AppColors.darkBlue : treasure),
                      fontSize: SizeTokens.f14,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
                if (hasDetails)
                  IconButton(
                    onPressed: _showDetails,
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Detaylar',
                    icon: Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.gray,
                      size: SizeTokens.p24,
                    ),
                  ),
                if (!s.completed &&
                    s.eligible &&
                    !isSellerAccount(context)) ...[
                  SizedBox(width: SizeTokens.p4),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const QrScannerView()),
                    ),
                    icon: Icon(
                      Icons.qr_code_scanner_rounded,
                      size: SizeTokens.p18,
                    ),
                    label: Text(
                      'QR Tara',
                      style: TextStyle(
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeTokens.p12,
                        vertical: SizeTokens.p10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SizeTokens.r12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

TextStyle _meta() => TextStyle(
  fontSize: SizeTokens.f12,
  color: Colors.grey.shade600,
  fontWeight: FontWeight.w500,
);

/// Beyaz, ince gri çerçeveli kart (Kazandıklarım kartı ile aynı).
class PlainCard extends StatelessWidget {
  final Widget header;
  final List<Widget> body;
  const PlainCard({super.key, required this.header, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: SizeTokens.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(SizeTokens.r8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: EdgeInsets.all(SizeTokens.p16), child: header),
          if (body.isNotEmpty) ...[
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Padding(
              padding: EdgeInsets.all(SizeTokens.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: body,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kazandıklarım kartındaki mavi "Detaylar" düğmesi.
class DetailsButton extends StatelessWidget {
  final bool open;
  final VoidCallback onTap;
  const DetailsButton({super.key, required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: SizeTokens.p10, vertical: 0),
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SizeTokens.r6),
        ),
      ),
      child: Text(
        open ? 'Kapat' : 'Detaylar',
        style: TextStyle(fontWeight: FontWeight.w400, fontSize: SizeTokens.f16),
      ),
    );
  }
}

bool _sameText(String a, String b) =>
    a.trim().toLowerCase() == b.trim().toLowerCase();

class _Note extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Note({
    required this.icon,
    required this.text,
    this.color = AppColors.gray,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: SizeTokens.p10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: SizeTokens.p2),
            child: Icon(icon, size: SizeTokens.p14, color: color),
          ),
          SizedBox(width: SizeTokens.p6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: SizeTokens.f12,
                color: color,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Türlere göre kartlar ─────────────────────────

class CounterCampaignCard extends StatelessWidget {
  final CounterCampaign campaign;
  const CounterCampaignCard({super.key, required this.campaign});

  @override
  Widget build(BuildContext context) {
    final c = campaign;
    final next = c.nextTier;
    final later = next == null
        ? const <CounterTier>[]
        : c.tiers.where((t) => !t.reached && t.count > next.count).toList();
    return CampaignCard(
      summary: summarizeCounter(c),
      description: c.description,
      details: [
        for (final t in later)
          _Note(
            icon: Icons.trending_up_rounded,
            color: AppColors.darkBlue,
            text:
                'Sonra: ${t.count} barkodda +${formatDp(t.rewardTokens)} DP${t.gift != null ? ' + ${t.gift!.name}' : ''}',
          ),
        if (c.periodType == 'month')
          const _Note(
            icon: Icons.restart_alt_rounded,
            text: 'Sayaç her ay başında sıfırlanır.',
          ),
        if (c.periodType == 'sliding' && c.windowHours != null)
          _Note(
            icon: Icons.timer_outlined,
            text: 'Son ${c.windowHours} saat içinde okuttukların sayılır.',
          ),
      ],
    );
  }
}

class SetCampaignCard extends StatelessWidget {
  final SetCampaign campaign;
  const SetCampaignCard({super.key, required this.campaign});

  @override
  Widget build(BuildContext context) {
    final c = campaign;
    final groups = c.groups ?? const <SetGroup>[];
    final listMode = c.groupMode == 'list' && groups.isNotEmpty;
    return CampaignCard(
      summary: summarizeSet(c),
      description: c.description,
      details: [
        if (listMode)
          for (final g in groups) _SetGroupRow(group: g)
        else
          Padding(
            padding: EdgeInsets.only(top: SizeTokens.p10),
            child: Row(
              children: [
                Expanded(child: Text('Farklı grup', style: _caption())),
                Text('${c.groupsDone}/${c.minGroups}', style: _body()),
              ],
            ),
          ),
        if (listMode && c.totalTarget > 0)
          Padding(
            padding: EdgeInsets.only(top: SizeTokens.p6),
            child: Row(
              children: [
                Expanded(child: Text('Toplam barkod', style: _caption())),
                Text('${c.totalCurrent}/${c.totalTarget}', style: _body()),
              ],
            ),
          ),
        if (c.minPerGroup > 1)
          _Note(
            icon: Icons.info_outline_rounded,
            text: 'Her gruptan en az ${c.minPerGroup} barkod gerekir.',
          ),
        if (c.periodType == 'month')
          const _Note(
            icon: Icons.restart_alt_rounded,
            text: 'Her ay yeniden kazanılabilir.',
          ),
      ],
    );
  }
}

class _SetGroupRow extends StatelessWidget {
  final SetGroup group;
  const _SetGroupRow({required this.group});

  @override
  Widget build(BuildContext context) {
    final g = group;
    return Padding(
      padding: EdgeInsets.only(top: SizeTokens.p8),
      child: Row(
        children: [
          Icon(
            g.done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: SizeTokens.p20,
            color: g.done ? kSuccessDark : AppColors.titleLight,
          ),
          SizedBox(width: SizeTokens.p8),
          Expanded(child: Text(g.name, style: _body())),
          SizedBox(width: SizeTokens.p8),
          Text(
            g.done ? 'Tamam' : '${g.count}/${g.required}',
            style: TextStyle(
              fontSize: SizeTokens.f13,
              fontWeight: FontWeight.w700,
              color: g.done ? kSuccessDark : AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }
}

class FirstUseCampaignCard extends StatelessWidget {
  final FirstUseCampaign campaign;
  const FirstUseCampaignCard({super.key, required this.campaign});

  @override
  Widget build(BuildContext context) {
    final c = campaign;
    const order = {'progress': 0, 'available': 1, 'done': 2, 'unavailable': 3};
    final groups = [...c.groups]
      ..sort((a, b) => (order[a.status] ?? 9).compareTo(order[b.status] ?? 9));
    return CampaignCard(
      summary: summarizeFirstUse(c),
      description: c.description,
      details: [
        SizedBox(height: SizeTokens.p10),
        Wrap(
          spacing: SizeTokens.p8,
          runSpacing: SizeTokens.p8,
          children: [for (final g in groups) _FirstUseChip(group: g)],
        ),
        if (c.windowDays > 0)
          _Note(
            icon: Icons.timer_outlined,
            text:
                'Bir gruptaki ilk okutmadan sonra ${c.windowDays} gün içinde ${c.requiredCount} barkodu tamamla.',
          ),
      ],
    );
  }
}

class _FirstUseChip extends StatelessWidget {
  final FirstUseGroup group;
  const _FirstUseChip({required this.group});

  @override
  Widget build(BuildContext context) {
    final g = group;
    final (
      Color fg,
      Color bg,
      String? tail,
      IconData? icon,
    ) = switch (g.status) {
      'done' => (
        kSuccessDark,
        kSuccessGreen.withValues(alpha: 0.1),
        null,
        Icons.check_circle_rounded,
      ),
      'progress' => (
        AppColors.blue,
        AppColors.blue.withValues(alpha: 0.1),
        '${g.count}/${g.required}',
        null,
      ),
      'unavailable' => (AppColors.gray, AppColors.background, null, null),
      _ => (AppColors.darkBlue, AppColors.background, 'Yeni', null),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeTokens.p10,
        vertical: SizeTokens.p6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SizeTokens.r10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: SizeTokens.p14, color: fg),
            SizedBox(width: SizeTokens.p4),
          ],
          Text(
            g.name,
            style: TextStyle(
              color: fg,
              fontSize: SizeTokens.f13,
              fontWeight: FontWeight.w600,
              decoration: g.status == 'unavailable'
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
          if (tail != null) ...[
            SizedBox(width: SizeTokens.p6),
            Text(
              tail,
              style: TextStyle(
                color: fg,
                fontSize: SizeTokens.f12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

const _monthsShort = [
  'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', //
  'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
];

String _periodLabel(StreakPeriod p, String unit) {
  if (p.isCurrent) return unit == 'week' ? 'Bu hafta' : 'Bu ay';
  if (unit == 'month') {
    final parts = p.key.split('-');
    final m = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (m != null && m >= 1 && m <= 12) return _monthsShort[m - 1];
  }
  final d = DateTime.tryParse(p.start);
  return d != null ? '${d.day} ${_monthsShort[d.month - 1]}' : p.key;
}

class StreakCampaignCard extends StatelessWidget {
  final StreakCampaign campaign;
  const StreakCampaignCard({super.key, required this.campaign});

  @override
  Widget build(BuildContext context) {
    final c = campaign;
    final unit = c.periodUnit == 'week' ? 'hafta' : 'ay';
    return CampaignCard(
      summary: summarizeStreak(c),
      description: c.description,
      details: [
        SizedBox(height: SizeTokens.p12),
        Row(
          children: [
            for (var i = 0; i < c.periods.length; i++) ...[
              if (i > 0) SizedBox(width: SizeTokens.p8),
              Expanded(
                child: _PeriodBox(
                  period: c.periods[i],
                  label: _periodLabel(c.periods[i], c.periodUnit),
                ),
              ),
            ],
          ],
        ),
        _Note(
          icon: Icons.info_outline_rounded,
          text:
              'Her $unit en az ${c.minPerPeriod} barkod okut. Bir $unit kaçırırsan seri sıfırlanır.',
        ),
        if (c.groups != null && c.groups!.isNotEmpty)
          _Note(
            icon: Icons.category_outlined,
            text: 'Sayılan gruplar: ${c.groups!.join(', ')}',
          ),
        if (c.repeatable && c.timesEarned > 0)
          _Note(
            icon: Icons.repeat_rounded,
            text:
                'Bu bonusu ${c.timesEarned} kez kazandın, tekrar kazanabilirsin.',
            color: kSuccessDark,
          ),
      ],
    );
  }
}

class _PeriodBox extends StatelessWidget {
  final StreakPeriod period;
  final String label;
  const _PeriodBox({required this.period, required this.label});

  @override
  Widget build(BuildContext context) {
    final p = period;
    final done = p.done && !p.used;
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: SizeTokens.p40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done
                ? kSuccessGreen.withValues(alpha: 0.12)
                : (p.isCurrent
                      ? AppColors.blue.withValues(alpha: 0.08)
                      : AppColors.background),
            borderRadius: BorderRadius.circular(SizeTokens.r10),
            border: p.isCurrent
                ? Border.all(color: AppColors.blue, width: 1.5)
                : null,
          ),
          child: done
              ? Icon(
                  Icons.check_rounded,
                  color: kSuccessDark,
                  size: SizeTokens.p20,
                )
              : Text(
                  '${p.count}/${p.target}',
                  style: TextStyle(
                    color: p.isCurrent ? AppColors.blue : AppColors.gray,
                    fontSize: SizeTokens.f13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        SizedBox(height: SizeTokens.p4),
        Text(
          label,
          style: TextStyle(
            fontSize: SizeTokens.f12,
            fontWeight: p.isCurrent ? FontWeight.w700 : FontWeight.w400,
            color: p.isCurrent ? AppColors.blue : AppColors.gray,
          ),
        ),
      ],
    );
  }
}

/// Ek DryPara (çarpan) "güçlendirme" bandı: turuncu zeminde büyük oran,
/// hangi üründe geçerli ve ne zamana kadar.
/// Ek DryPara kampanyası: düz mavi şerit, dokununca ayrıntılar açılır.
class MultiplierCampaignCard extends StatelessWidget {
  final MultiplierCampaign campaign;
  const MultiplierCampaignCard({super.key, required this.campaign});

  String get _scope => switch (campaign.scopeType) {
    'products' => (campaign.products ?? const []).map((p) => p.name).join(', '),
    'category' => '${campaign.category?.name ?? ''} grubu',
    _ => 'Tüm ürünler',
  };

  @override
  Widget build(BuildContext context) {
    final c = campaign;
    final active = c.eligible;
    final left = timeLeft(c.endsAt);
    final meta = !active && c.isRegional
        ? 'Sadece ${(c.cities ?? const []).join(', ')} için geçerli'
        : left;
    final white = Colors.white.withValues(alpha: 0.85);

    return Padding(
      padding: EdgeInsets.only(bottom: SizeTokens.p12),
      child: Material(
        color: active ? AppColors.blue : AppColors.gray,
        borderRadius: BorderRadius.circular(SizeTokens.r20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showDetails(context),
          child: Padding(
            padding: EdgeInsets.all(SizeTokens.p16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: SizeTokens.f16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: SizeTokens.p4),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '$_scope okutana '),
                            TextSpan(
                              text: '${bonusLabel(c)} fazla DryPara',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: SizeTokens.f14,
                          height: 1.3,
                        ),
                      ),
                      if (meta.isNotEmpty) ...[
                        SizedBox(height: SizeTokens.p4),
                        Text(
                          meta,
                          style: TextStyle(
                            color: white,
                            fontSize: SizeTokens.f12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: SizeTokens.p8),
                Icon(Icons.chevron_right_rounded, color: white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    final c = campaign;
    final active = c.eligible;
    final left = timeLeft(c.endsAt);
    final cities = (c.cities ?? const []).join(', ');
    // Satıcı barkod okutamaz: QR / adres yönlendirmesi gösterilmez.
    final seller = isSellerAccount(context, listen: false);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SizeTokens.r24),
        ),
      ),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            SizeTokens.p24,
            SizeTokens.p24,
            SizeTokens.p24,
            SizeTokens.p16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                c.name,
                style: TextStyle(
                  color: AppColors.darkBlue,
                  fontSize: SizeTokens.f20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (c.description.isNotEmpty) ...[
                SizedBox(height: SizeTokens.p8),
                Text(
                  c.description,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: SizeTokens.f14,
                    height: 1.4,
                  ),
                ),
              ],
              SizedBox(height: SizeTokens.p16),
              _detail('Geçerli ürünler', _scope),
              SizedBox(height: SizeTokens.p12),
              _detail('Ek DryPara', bonusLabel(c)),
              if (left.isNotEmpty) ...[
                SizedBox(height: SizeTokens.p12),
                _detail('Süre', left),
              ],
              if (c.timesApplied > 0) ...[
                SizedBox(height: SizeTokens.p12),
                _detail(
                  'Kazandığın',
                  '${c.timesApplied} kez, +${formatDp(c.totalBonusEarned)} DP',
                ),
              ],
              if (c.isRegional) ...[
                SizedBox(height: SizeTokens.p12),
                _detail(
                  'Bölge',
                  active
                      ? '$cities (adresin uygun)'
                      : '$cities (kayıtlı adresin bu şehirde olmalı)',
                ),
              ],
              if (!seller) ...[
                SizedBox(height: SizeTokens.p20),
                SizedBox(
                  height: SizeTokens.p48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(sheet).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => active
                              ? const QrScannerView()
                              : const AddressesView(),
                        ),
                      );
                    },
                    icon: Icon(
                      active
                          ? Icons.qr_code_scanner_rounded
                          : Icons.add_location_alt_outlined,
                      size: SizeTokens.p20,
                    ),
                    label: Text(
                      active ? 'QR Tara' : 'Adreslerimi düzenle',
                      style: TextStyle(
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SizeTokens.r12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 2,
        child: Text(
          label,
          style: TextStyle(
            fontSize: SizeTokens.f12,
            color: AppColors.gray,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      Expanded(
        flex: 4,
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: SizeTokens.f12,
            color: AppColors.darkBlue,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}
