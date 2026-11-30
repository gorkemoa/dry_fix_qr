import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../core/responsive/size_config.dart';
import '../../core/responsive/size_tokens.dart';
import '../../core/widgets/app_ui.dart';
import '../../viewmodels/campaigns_view_model.dart';
import 'widgets/campaign_cards.dart';

enum _Filter { all, counter, set, firstUse, streak, multiplier }

extension on _Filter {
  String get label => switch (this) {
    _Filter.all => 'Tümü',
    _Filter.counter => 'Hedefler',
    _Filter.set => 'Setler',
    _Filter.firstUse => 'İlk kullanım',
    _Filter.streak => 'Süreklilik',
    _Filter.multiplier => 'Ek DryPara',
  };
}

/// Kampanyalar.
///
/// Üstte şu an geçerli ek DryPara fırsatları; altında her kampanya bir
/// "ödül yolu" (geçilen duraklar, maskotun beklediği sıradaki durak, sonda
/// ödül sandığı) ve tamamlananlar.
class CampaignsView extends StatefulWidget {
  const CampaignsView({super.key});

  @override
  State<CampaignsView> createState() => _CampaignsViewState();
}

class _Item {
  final _Filter type;
  final CampaignSummary? summary;
  final Widget card;
  const _Item(this.type, this.summary, this.card);
}

class _CampaignsViewState extends State<CampaignsView> {
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CampaignsViewModel>().fetch();
    });
  }

  int _count(CampaignsViewModel vm, _Filter f) => switch (f) {
    _Filter.all => vm.totalCount,
    _Filter.counter => vm.counters.length,
    _Filter.set => vm.sets.length,
    _Filter.firstUse => vm.firstUse.length,
    _Filter.streak => vm.streaks.length,
    _Filter.multiplier => vm.multipliers.length,
  };

  List<_Item> _items(CampaignsViewModel vm) => [
    for (final c in vm.counters)
      _Item(
        _Filter.counter,
        summarizeCounter(c),
        CounterCampaignCard(campaign: c),
      ),
    for (final c in vm.sets)
      _Item(_Filter.set, summarizeSet(c), SetCampaignCard(campaign: c)),
    for (final c in vm.firstUse)
      _Item(
        _Filter.firstUse,
        summarizeFirstUse(c),
        FirstUseCampaignCard(campaign: c),
      ),
    for (final c in vm.streaks)
      _Item(
        _Filter.streak,
        summarizeStreak(c),
        StreakCampaignCard(campaign: c),
      ),
    for (final c in vm.multipliers)
      _Item(_Filter.multiplier, null, MultiplierCampaignCard(campaign: c)),
  ];

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final vm = context.watch<CampaignsViewModel>();

    Widget body;
    if (!vm.loaded && vm.isLoading) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.darkBlue),
      );
    } else if (!vm.loaded) {
      body = AppErrorState(
        message: vm.errorMessage ?? 'Kampanyalar yüklenemedi.',
        onRetry: () => vm.fetch(force: true),
      );
    } else if (vm.totalCount == 0) {
      body = RefreshIndicator(
        color: AppColors.darkBlue,
        onRefresh: () => vm.fetch(force: true),
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: c.maxHeight,
              child: const Center(
                child: AppEmptyState(
                  icon: Icons.local_offer_outlined,
                  title: 'Aktif Kampanya Yok',
                  message: 'Yeni kampanyalar başladığında burada görünecek.',
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      final items = _items(vm);

      bool show(_Item i) => _filter == _Filter.all || _filter == i.type;
      final shown = items.where(show).toList();
      final running = shown
          .where((i) => i.summary != null && !i.summary!.completed)
          .toList();
      final bonus = shown.where((i) => i.summary == null).toList();
      final done = shown
          .where((i) => i.summary != null && i.summary!.completed)
          .toList();
      final filters = _Filter.values
          .where((f) => f == _Filter.all || _count(vm, f) > 0)
          .toList();

      body = RefreshIndicator(
        color: AppColors.darkBlue,
        onRefresh: () => vm.fetch(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            SizeTokens.p20,
            SizeTokens.p20,
            SizeTokens.p20,
            SizeTokens.p32,
          ),
          children: [
            if (vm.totalCount > 4 && filters.length > 2) ...[
              SizedBox(
                height: SizeTokens.p40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (_, _) => SizedBox(width: SizeTokens.p8),
                  itemBuilder: (_, i) {
                    final f = filters[i];
                    return AppFilterChip(
                      label: '${f.label} (${_count(vm, f)})',
                      selected: f == _filter,
                      onTap: () => setState(() => _filter = f),
                    );
                  },
                ),
              ),
              SizedBox(height: SizeTokens.p16),
            ],
            if (bonus.isNotEmpty) ...[
              const AppSectionHeader('Şu an ek DryPara'),
              for (final i in bonus) i.card,
              SizedBox(height: SizeTokens.p8),
            ],
            if (running.isNotEmpty) ...[
              AppSectionHeader('Ödül yolların (${running.length})'),
              for (final i in running) i.card,
            ],
            if (done.isNotEmpty) ...[
              SizedBox(height: SizeTokens.p12),
              AppSectionHeader('Tamamlanan (${done.length})'),
              for (final i in done) i.card,
            ],
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.blue,
      appBar: appSecondaryBar(context, 'Kampanyalar', color: AppColors.blue),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(SizeTokens.r32),
                ),
              ),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}
