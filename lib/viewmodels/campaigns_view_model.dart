import 'package:flutter/foundation.dart';
import '../core/network/api_result.dart';
import '../core/utils/logger.dart';
import '../models/campaign_models.dart';
import '../services/campaign_service.dart';

/// Kampanyalar sekmesi: 5 liste ucu paralel çağrılır. Biri hata verse de
/// diğerleri gösterilir; hepsi hata verirse [errorMessage] dolar.
class CampaignsViewModel extends ChangeNotifier {
  final CampaignService _service;

  CampaignsViewModel(this._service);

  List<CounterCampaign> counters = const [];
  List<SetCampaign> sets = const [];
  List<FirstUseCampaign> firstUse = const [];
  List<StreakCampaign> streaks = const [];
  List<MultiplierCampaign> multipliers = const [];

  bool _loaded = false;
  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _lastFetch;

  bool get loaded => _loaded;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalCount =>
      counters.length + sets.length + firstUse.length + streaks.length + multipliers.length;

  /// Ekran her açıldığında çağrılır; 120/dk sınırına takılmamak için
  /// [force] olmadan 30 sn içinde tekrar istek atmaz.
  Future<void> fetch({bool force = false}) async {
    if (_isLoading) return;
    if (!force && _lastFetch != null && DateTime.now().difference(_lastFetch!) < const Duration(seconds: 30)) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final results = await Future.wait([
      _service.fetchCounters(),
      _service.fetchSets(),
      _service.fetchFirstUse(),
      _service.fetchStreaks(),
      _service.fetchMultipliers(),
    ]);

    var failures = 0;
    String? firstError;
    T? take<T>(ApiResult<T> r) {
      if (r is Success<T>) return r.data;
      failures++;
      firstError ??= (r as Failure<T>).errorMessage;
      return null;
    }

    counters = take(results[0] as ApiResult<List<CounterCampaign>>) ?? counters;
    sets = take(results[1] as ApiResult<List<SetCampaign>>) ?? sets;
    firstUse = take(results[2] as ApiResult<List<FirstUseCampaign>>) ?? firstUse;
    streaks = take(results[3] as ApiResult<List<StreakCampaign>>) ?? streaks;
    multipliers = take(results[4] as ApiResult<List<MultiplierCampaign>>) ?? multipliers;

    if (failures == results.length && !_loaded) {
      _errorMessage = firstError ?? 'Kampanyalar yüklenemedi.';
    } else {
      _loaded = true;
      _lastFetch = DateTime.now();
    }
    if (failures > 0) {
      Logger.warning('CampaignsViewModel: $failures uç hata verdi: $firstError');
    }

    _isLoading = false;
    notifyListeners();
  }
}
