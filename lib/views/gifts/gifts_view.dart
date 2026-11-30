import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../core/responsive/size_config.dart';
import '../../core/responsive/size_tokens.dart';
import '../../core/widgets/app_ui.dart';
import '../../models/qr_verify_response.dart' show GiftItem;
import '../../viewmodels/gift_view_model.dart';

const _steps = ['pending', 'preparing', 'shipped', 'delivered'];
const _stepLabels = ['Bekliyor', 'Hazırlanıyor', 'Gönderildi', 'Teslim edildi'];

String _sourceLabel(String source) => switch (source) {
  'campaign' => 'Hedef kampanyası',
  'set' => 'Set kampanyası',
  'first_use' => 'İlk kullanım',
  'streak' => 'Süreklilik',
  'referral' => 'Davet ödülü',
  'badge' => 'Rozet ödülü',
  _ => 'Kampanya',
};

String _shortDate(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '';
  const m = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];
  return '${d.day} ${m[d.month - 1]}';
}

enum _Filter { all, active, delivered }

/// "Hediyelerim": kampanya, rozet ve davetten kazanılan hediye ürünler.
class GiftsView extends StatefulWidget {
  const GiftsView({super.key});

  @override
  State<GiftsView> createState() => _GiftsViewState();
}

class _GiftsViewState extends State<GiftsView> {
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GiftViewModel>().fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final vm = context.watch<GiftViewModel>();
    final gifts = vm.gifts;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appSecondaryBar(context, 'Hediyelerim'),
      body: Builder(
        builder: (context) {
          if (gifts == null && vm.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.darkBlue),
            );
          }
          if (gifts == null) {
            return AppErrorState(
              message: vm.errorMessage ?? 'Hediyeler yüklenemedi.',
              onRetry: vm.fetch,
            );
          }
          if (gifts.isEmpty) {
            return const Center(
              child: AppEmptyState(
                icon: Icons.card_giftcard_outlined,
                title: 'Henüz Hediye Yok',
                message:
                    'Kampanyaları tamamladığında, rozet kazandığında veya davetin ödüllendiğinde hediyelerin burada görünür.',
              ),
            );
          }
          final shown = gifts
              .where(
                (g) => switch (_filter) {
                  _Filter.all => true,
                  _Filter.active =>
                    g.status != 'delivered' && g.status != 'cancelled',
                  _Filter.delivered => g.status == 'delivered',
                },
              )
              .toList();

          return RefreshIndicator(
            color: AppColors.darkBlue,
            onRefresh: vm.fetch,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.all(SizeTokens.p24),
              children: [
                _SummaryCard(gifts: gifts),
                if (gifts.length > 3) ...[
                  SizedBox(height: SizeTokens.p24),
                  Wrap(
                    spacing: 0,
                    runSpacing: SizeTokens.p8,
                    children: [
                      for (final (f, label) in const [
                        (_Filter.all, 'Tümü'),
                        (_Filter.active, 'Devam eden'),
                        (_Filter.delivered, 'Teslim edilen'),
                      ]) ...[
                        ChoiceChip(
                          label: Text(label),
                          selected: _filter == f,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _filter = f),
                          selectedColor: AppColors.darkBlue,
                          backgroundColor: AppColors.white,
                          side: BorderSide(
                            color: _filter == f
                                ? AppColors.darkBlue
                                : AppColors.titleLight,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(SizeTokens.r20),
                          ),
                          labelStyle: TextStyle(
                            color: _filter == f
                                ? AppColors.white
                                : AppColors.darkBlue,
                            fontSize: SizeTokens.f13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: SizeTokens.p8),
                      ],
                    ],
                  ),
                ],
                SizedBox(height: SizeTokens.p16),
                if (shown.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: SizeTokens.p32),
                    child: Text(
                      'Bu filtrede hediye yok.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: SizeTokens.f14,
                      ),
                    ),
                  )
                else
                  for (final g in shown) _GiftCard(gift: g),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final List<GiftItem> gifts;
  const _SummaryCard({required this.gifts});

  @override
  Widget build(BuildContext context) {
    final valid = gifts.where((g) => g.status != 'cancelled');
    final waiting = valid
        .where((g) => g.status == 'pending' || g.status == 'preparing')
        .length;
    final onTheWay = valid.where((g) => g.status == 'shipped').length;
    final delivered = valid.where((g) => g.status == 'delivered').length;
    final white70 = AppColors.white.withValues(alpha: 0.8);

    Widget stat(int v, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$v',
            style: TextStyle(
              color: AppColors.white,
              fontSize: SizeTokens.f24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: white70, fontSize: SizeTokens.f12),
          ),
        ],
      ),
    );

    return AppGradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kazandığın hediyeler',
            style: TextStyle(
              color: white70,
              fontSize: SizeTokens.f13,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: SizeTokens.p4),
          Text(
            '${valid.length} hediye',
            style: TextStyle(
              color: AppColors.white,
              fontSize: SizeTokens.f32,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: SizeTokens.p16),
          Row(
            children: [
              stat(waiting, 'Hazırlanıyor'),
              stat(onTheWay, 'Yolda'),
              stat(delivered, 'Teslim edildi'),
            ],
          ),
        ],
      ),
    );
  }
}

class _GiftCard extends StatelessWidget {
  final GiftItem gift;
  const _GiftCard({required this.gift});

  @override
  Widget build(BuildContext context) {
    final g = gift;
    final cancelled = g.status == 'cancelled';
    final image = g.product?.image;
    final placeholder = Icon(
      Icons.card_giftcard_rounded,
      color: kWarnAmber,
      size: SizeTokens.p24,
    );

    return AppCard(
      margin: EdgeInsets.only(bottom: SizeTokens.p16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: SizeTokens.p56,
                height: SizeTokens.p56,
                padding: EdgeInsets.all(SizeTokens.p6),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(SizeTokens.r12),
                ),
                child: Opacity(
                  opacity: cancelled ? 0.4 : 1,
                  child: (image ?? '').isNotEmpty
                      ? Image.network(
                          image!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => placeholder,
                        )
                      : placeholder,
                ),
              ),
              SizedBox(width: SizeTokens.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.product?.name ?? 'Hediye ürün',
                      style: TextStyle(
                        color: cancelled ? AppColors.gray : AppColors.darkBlue,
                        fontSize: SizeTokens.f14,
                        fontWeight: FontWeight.bold,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    SizedBox(height: SizeTokens.p2),
                    Text(
                      [
                        _sourceLabel(g.source),
                        if (g.sourceName.isNotEmpty) g.sourceName,
                      ].join(' · '),
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: SizeTokens.f12,
                      ),
                    ),
                    if (_shortDate(g.createdAt).isNotEmpty)
                      Text(
                        '${_shortDate(g.createdAt)} tarihinde kazanıldı',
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
          SizedBox(height: SizeTokens.p16),
          if (cancelled)
            const AppStatusChip(
              label: 'Bu hediye iptal edildi',
              color: Colors.red,
              icon: Icons.cancel_rounded,
            )
          else ...[
            _Timeline(gift: g),
            if (g.stockWaiting && g.status != 'delivered') ...[
              SizedBox(height: SizeTokens.p12),
              Container(
                padding: EdgeInsets.all(SizeTokens.p8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(SizeTokens.r8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.hourglass_top_rounded,
                      size: SizeTokens.p14,
                      color: kWarnAmber,
                    ),
                    SizedBox(width: SizeTokens.p6),
                    Expanded(
                      child: Text(
                        'Ürün şu an stokta yok. Stok gelince hazırlanıp gönderilecek.',
                        style: TextStyle(
                          color: kWarnAmber,
                          fontSize: SizeTokens.f12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final GiftItem gift;
  const _Timeline({required this.gift});

  @override
  Widget build(BuildContext context) {
    final idx = _steps.indexOf(gift.status).clamp(0, _steps.length - 1);
    final isDelivered = gift.status == 'delivered';
    final dates = [
      _shortDate(gift.createdAt),
      '',
      _shortDate(gift.shippedAt),
      _shortDate(gift.deliveredAt),
    ];
    final dot = SizeTokens.p20;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 0
                            ? Colors.transparent
                            : (i <= idx ? Colors.green : AppColors.titleLight),
                      ),
                    ),
                    Container(
                      width: dot,
                      height: dot,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < idx || (i == idx && isDelivered)
                            ? Colors.green
                            : AppColors.white,
                        border: Border.all(
                          color: i <= idx ? Colors.green : AppColors.titleLight,
                          width: 2,
                        ),
                      ),
                      child: i < idx || (i == idx && isDelivered)
                          ? Icon(
                              Icons.check_rounded,
                              size: dot * 0.65,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == _steps.length - 1
                            ? Colors.transparent
                            : (i < idx ? Colors.green : AppColors.titleLight),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeTokens.p6),
                Text(
                  _stepLabels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: SizeTokens.f11,
                    fontWeight: i == idx ? FontWeight.bold : FontWeight.w500,
                    color: i <= idx ? AppColors.darkBlue : AppColors.gray,
                  ),
                ),
                if (i <= idx && dates[i].isNotEmpty)
                  Text(
                    dates[i],
                    style: TextStyle(
                      fontSize: SizeTokens.f11,
                      color: AppColors.gray,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
