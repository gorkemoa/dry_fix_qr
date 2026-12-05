import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/app_theme.dart';
import '../../core/responsive/size_config.dart';
import '../../core/responsive/size_tokens.dart';
import '../../core/utils/account_type.dart';
import '../../core/utils/format_utils.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/dp_symbol.dart';
import '../../models/qr_verify_response.dart' show GiftProduct;
import '../../models/referral_model.dart';
import '../../viewmodels/referral_view_model.dart';
import 'widgets/seller_share_card.dart';

/// "Arkadaşını Davet Et" sayfası.
class ReferralView extends StatefulWidget {
  const ReferralView({super.key});

  @override
  State<ReferralView> createState() => _ReferralViewState();
}

class _ReferralViewState extends State<ReferralView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReferralViewModel>().fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final vm = context.watch<ReferralViewModel>();
    final s = vm.summary;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appSecondaryBar(context, 'Arkadaşını Davet Et'),
      body: Builder(
        builder: (context) {
          if (s == null && vm.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.darkBlue),
            );
          }
          if (s == null) {
            return AppErrorState(
              message: vm.errorMessage ?? 'Davet bilgileri yüklenemedi.',
              onRetry: vm.fetch,
            );
          }
          if (!s.enabled) {
            return const Center(
              child: AppEmptyState(
                icon: Icons.group_add_outlined,
                title: 'Davet Sistemi Kapalı',
                message: 'Arkadaşını davet etme şu an kullanılamıyor.',
              ),
            );
          }
          return RefreshIndicator(
            color: AppColors.darkBlue,
            onRefresh: vm.fetch,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.all(SizeTokens.p24),
              children: [
                _HeroCard(summary: s),
                SizedBox(height: SizeTokens.p16),
                if (s.sellerShare != null) ...[
                  SellerShareCard(share: s.sellerShare!),
                  SizedBox(height: SizeTokens.p16),
                ],
                _CodeCard(code: s.code, shareText: s.shareText),
                SizedBox(height: SizeTokens.p16),
                _StatsRow(
                  stats: s.stats,
                  // Satıcıda ekip payından ayrı olduğu anlaşılsın.
                  earnedLabel: s.sellerShare != null
                      ? 'Davet ödülü'
                      : 'Kazancın',
                ),
                // Satıcı davet kodu giremez (sunucu da can_apply=false yollar).
                if (s.rules.canApply && !isSellerAccount(context)) ...[
                  SizedBox(height: SizeTokens.p32),
                  const AppSectionHeader('Davet Kodun Var mı?'),
                  const _ApplyCodeCard(),
                ],
                if (s.referredBy != null) ...[
                  SizedBox(height: SizeTokens.p32),
                  const AppSectionHeader('Seni Davet Eden'),
                  _ReferredByCard(referredBy: s.referredBy!),
                ],
                SizedBox(height: SizeTokens.p32),
                const AppSectionHeader('Nasıl Çalışır?'),
                _HowItWorks(rules: s.rules),
                SizedBox(height: SizeTokens.p32),
                AppSectionHeader(
                  'Davet Ettiklerin',
                  trailing: s.rules.maxInvites > 0
                      ? Text(
                          '${s.stats.invited}/${s.rules.maxInvites}',
                          style: TextStyle(
                            fontSize: SizeTokens.f13,
                            color: AppColors.gray,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                if (s.invites.isEmpty)
                  const AppCard(
                    child: AppEmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'Henüz Davet Yok',
                      message:
                          'Kodunu paylaş, katılan arkadaşların burada görünsün.',
                    ),
                  )
                else
                  AppCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeTokens.p16,
                      vertical: SizeTokens.p4,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < s.invites.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: Color(0xFFEEEEEE)),
                          _InviteRow(invite: s.invites[i]),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final ReferralSummary summary;
  const _HeroCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final r = summary.rules;
    final same = r.inviterReward == r.inviteeReward;
    final white70 = AppColors.white.withValues(alpha: 0.8);

    return AppGradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            same ? 'İkiniz de kazanın' : 'Sen ve arkadaşın kazanın',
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
                '+${formatDp(r.inviterReward)}',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: SizeTokens.f32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: SizeTokens.p4),
              DpSymbol(size: SizeTokens.p32, color: white70),
              if (!same) ...[
                SizedBox(width: SizeTokens.p8),
                Text(
                  '/ arkadaşına +${formatDp(r.inviteeReward)}',
                  style: TextStyle(
                    color: white70,
                    fontSize: SizeTokens.f14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: SizeTokens.p12),
          Text(
            'Arkadaşın ilk ${r.requiredScans} ürününü okuttuğunda ödüller ikinizin hesabına yüklenir.',
            style: TextStyle(
              color: white70,
              fontSize: SizeTokens.f13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeCard extends StatelessWidget {
  final String code;
  final String shareText;
  const _CodeCard({required this.code, required this.shareText});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Davet Kodun',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: SizeTokens.f13,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: SizeTokens.p8),
          InkWell(
            onTap: () => _copy(context),
            borderRadius: BorderRadius.circular(SizeTokens.r12),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: SizeTokens.p16,
                vertical: SizeTokens.p12,
              ),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(SizeTokens.r12),
                border: Border.all(color: AppColors.titleLight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      code,
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: SizeTokens.f24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.copy_rounded,
                    color: AppColors.blue,
                    size: SizeTokens.p20,
                  ),
                  SizedBox(width: SizeTokens.p4),
                  Text(
                    'Kopyala',
                    style: TextStyle(
                      color: AppColors.blue,
                      fontSize: SizeTokens.f13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: SizeTokens.p16),
          AppPrimaryButton(
            text: 'Davetini Paylaş',
            icon: Icons.ios_share_rounded,
            onPressed: () => _share(context),
          ),
        ],
      ),
    );
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: code));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Davet kodun kopyalandı'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _share(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    SharePlus.instance.share(
      ShareParams(
        text: shareText.isNotEmpty
            ? shareText
            : 'DryFix Usta davet kodum: $code',
        sharePositionOrigin: box != null
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final ReferralStats stats;
  final String earnedLabel;
  const _StatsRow({required this.stats, required this.earnedLabel});

  @override
  Widget build(BuildContext context) {
    Widget tile(String value, String label, {bool dp = false}) => Expanded(
      child: AppCard(
        padding: EdgeInsets.symmetric(
          vertical: SizeTokens.p16,
          horizontal: SizeTokens.p8,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: AppColors.darkBlue,
                      fontSize: SizeTokens.f20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (dp) ...[
                  SizedBox(width: SizeTokens.p2),
                  DpSymbol(size: SizeTokens.p14, color: AppColors.darkBlue),
                ],
              ],
            ),
            SizedBox(height: SizeTokens.p4),
            Text(
              label,
              style: TextStyle(color: AppColors.gray, fontSize: SizeTokens.f12),
            ),
          ],
        ),
      ),
    );

    return Row(
      children: [
        tile('${stats.invited}', 'Davet edilen'),
        SizedBox(width: SizeTokens.p8),
        tile('${stats.pending}', 'Bekleyen'),
        SizedBox(width: SizeTokens.p8),
        tile(formatDp(stats.totalEarned), earnedLabel, dp: true),
      ],
    );
  }
}

class _ApplyCodeCard extends StatefulWidget {
  const _ApplyCodeCard();

  @override
  State<_ApplyCodeCard> createState() => _ApplyCodeCardState();
}

class _ApplyCodeCardState extends State<_ApplyCodeCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    FocusScope.of(context).unfocus();
    final vm = context.read<ReferralViewModel>();
    final message = await vm.applyCode(_controller.text);
    if (!mounted || message == null) return;
    _controller.clear();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReferralViewModel>();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Arkadaşının kodunu gir, ilk ürünlerini okutunca sen de kazan.',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: SizeTokens.f13,
              height: 1.4,
            ),
          ),
          SizedBox(height: SizeTokens.p12),
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _apply(),
            onChanged: (_) => vm.clearApplyError(),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
              LengthLimitingTextInputFormatter(12),
              TextInputFormatter.withFunction(
                (_, v) => v.copyWith(text: v.text.toUpperCase()),
              ),
            ],
            style: TextStyle(
              color: AppColors.darkBlue,
              fontSize: SizeTokens.f16,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: 'Davet kodu',
              hintStyle: TextStyle(
                color: AppColors.darkBlue.withValues(alpha: 0.5),
                fontSize: SizeTokens.f14,
              ),
              prefixIcon: const Icon(
                Icons.card_giftcard_rounded,
                color: AppColors.blue,
              ),
              filled: true,
              fillColor: AppColors.white,
              errorText: vm.applyError,
              contentPadding: EdgeInsets.symmetric(
                horizontal: SizeTokens.p20,
                vertical: SizeTokens.p16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SizeTokens.r32),
                borderSide: BorderSide(
                  color: AppColors.darkBlue.withValues(alpha: 0.2),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SizeTokens.r32),
                borderSide: const BorderSide(color: AppColors.blue),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SizeTokens.r32),
                borderSide: const BorderSide(color: Colors.redAccent),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SizeTokens.r32),
                borderSide: const BorderSide(color: Colors.redAccent),
              ),
            ),
          ),
          SizedBox(height: SizeTokens.p12),
          AppPrimaryButton(
            text: 'Uygula',
            loading: vm.isApplying,
            onPressed: _apply,
          ),
        ],
      ),
    );
  }
}

class _ReferredByCard extends StatelessWidget {
  final ReferredBy referredBy;
  const _ReferredByCard({required this.referredBy});

  @override
  Widget build(BuildContext context) {
    final r = referredBy;
    final left = (r.required - r.scans).clamp(0, r.required);
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              _Avatar(name: r.name),
              SizedBox(width: SizeTokens.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.name,
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: SizeTokens.p2),
                    Text(
                      r.isRewarded
                          ? 'Davet ödülün yüklendi'
                          : '$left ürün okut, +${formatDp(r.reward)} DP kazan',
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: SizeTokens.f12,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusChip(status: r.status),
            ],
          ),
          if (!r.isRewarded && r.required > 0) ...[
            SizedBox(height: SizeTokens.p12),
            AppProgressBar(value: r.scans / r.required),
          ],
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  final ReferralRules rules;
  const _HowItWorks({required this.rules});

  @override
  Widget build(BuildContext context) {
    final gift = rules.inviterGift ?? rules.inviteeGift;
    final steps = <(IconData, String, String)>[
      (
        Icons.ios_share_rounded,
        'Kodunu paylaş',
        'WhatsApp veya SMS ile arkadaşına gönder.',
      ),
      (
        Icons.person_add_alt_1_outlined,
        'Arkadaşın kayıt olsun',
        'Kayıt olurken senin kodunu girer.',
      ),
      (
        Icons.qr_code_scanner_rounded,
        '${rules.requiredScans} ürün okutsun',
        'İlk ${rules.requiredScans} ürününü okutunca ödüller ikinize de yüklenir.',
      ),
    ];
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: SizeTokens.p16,
        vertical: SizeTokens.p4,
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Padding(
              padding: EdgeInsets.symmetric(vertical: SizeTokens.p12),
              child: Row(
                children: [
                  AppIconTile(steps[i].$1),
                  SizedBox(width: SizeTokens.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}. ${steps[i].$2}',
                          style: TextStyle(
                            color: AppColors.darkBlue,
                            fontSize: SizeTokens.f14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: SizeTokens.p2),
                        Text(
                          steps[i].$3,
                          style: TextStyle(
                            color: AppColors.gray,
                            fontSize: SizeTokens.f12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (gift != null) ...[
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            _GiftRow(gift: gift, forInvitee: rules.inviterGift == null),
          ],
        ],
      ),
    );
  }
}

class _GiftRow extends StatelessWidget {
  final GiftProduct gift;
  final bool forInvitee;
  const _GiftRow({required this.gift, required this.forInvitee});

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.card_giftcard_rounded,
      color: AppColors.blue,
      size: SizeTokens.p20,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeTokens.p12),
      child: Row(
        children: [
          Container(
            width: SizeTokens.p40,
            height: SizeTokens.p40,
            padding: EdgeInsets.all(SizeTokens.p4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(SizeTokens.r12),
            ),
            child: (gift.image ?? '').isNotEmpty
                ? Image.network(
                    gift.image!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => placeholder,
                  )
                : placeholder,
          ),
          SizedBox(width: SizeTokens.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hediye: ${gift.name}',
                  style: TextStyle(
                    color: AppColors.darkBlue,
                    fontSize: SizeTokens.f14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: SizeTokens.p2),
                Text(
                  forInvitee
                      ? 'Davet ettiğin arkadaşına verilir'
                      : 'Davet eden olarak sana verilir',
                  style: TextStyle(
                    color: AppColors.gray,
                    fontSize: SizeTokens.f12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InviteRow extends StatelessWidget {
  final ReferralInvite invite;
  const _InviteRow({required this.invite});

  @override
  Widget build(BuildContext context) {
    final i = invite;
    final pending = i.status == 'pending';
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeTokens.p12),
      child: Column(
        children: [
          Row(
            children: [
              _Avatar(name: i.name),
              SizedBox(width: SizeTokens.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i.name,
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: SizeTokens.p2),
                    Text(
                      pending
                          ? '${i.scans}/${i.required} ürün okuttu'
                          : i.status == 'rewarded'
                          ? '+${formatDp(i.earned)} DP kazandın'
                          : 'Davet iptal edildi',
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: SizeTokens.f12,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusChip(status: i.status),
            ],
          ),
          if (pending && i.required > 0) ...[
            SizedBox(height: SizeTokens.p8),
            AppProgressBar(value: i.scans / i.required),
          ],
          if (i.share != null) ...[
            SizedBox(height: SizeTokens.p8),
            _ShareLine(share: i.share!),
          ],
        ],
      ),
    );
  }
}

/// "%50 pay · Bitiş: 04.12.2027 · 310 DP"
class _ShareLine extends StatelessWidget {
  final InviteShare share;
  const _ShareLine({required this.share});

  @override
  Widget build(BuildContext context) {
    final until = share.until;
    String two(int n) => n.toString().padLeft(2, '0');
    final period = !share.active
        ? 'Süre doldu'
        : until != null
        ? 'Bitiş: ${two(until.day)}.${two(until.month)}.${until.year}'
        : null;
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        [
          '%${share.percent} pay',
          ?period,
          '${formatDp(share.earned)} DP',
        ].join(' · '),
        style: TextStyle(
          color: share.active ? AppColors.darkBlue : AppColors.gray,
          fontSize: SizeTokens.f12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  const _Avatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? trUpper(name.trim()[0]) : '?';
    return Container(
      width: SizeTokens.p40,
      height: SizeTokens.p40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: Border.all(
          color: AppColors.blue.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: AppColors.blue,
          fontSize: SizeTokens.f16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      'rewarded' => const AppStatusChip(
        label: 'Kazanıldı',
        color: Colors.green,
      ),
      'cancelled' => const AppStatusChip(label: 'İptal', color: Colors.red),
      _ => const AppStatusChip(label: 'Bekliyor', color: AppColors.blue),
    };
  }
}
