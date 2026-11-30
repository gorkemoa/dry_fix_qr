import '../app/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/network/api_result.dart';
import '../models/campaign_models.dart';

class CampaignService {
  final ApiClient _apiClient;

  CampaignService(this._apiClient);

  Future<ApiResult<T>> _get<T>(String url, T Function(dynamic) parse) async {
    try {
      final response = await _apiClient.get(url);
      return Success(parse(response));
    } on ApiException catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  Future<ApiResult<List<CounterCampaign>>> fetchCounters() =>
      _get(ApiConstants.campaigns, CampaignParsers.counters);

  Future<ApiResult<List<SetCampaign>>> fetchSets() =>
      _get(ApiConstants.setCampaigns, CampaignParsers.sets);

  Future<ApiResult<List<FirstUseCampaign>>> fetchFirstUse() =>
      _get(ApiConstants.firstUseCampaigns, CampaignParsers.firstUse);

  Future<ApiResult<List<StreakCampaign>>> fetchStreaks() =>
      _get(ApiConstants.streakCampaigns, CampaignParsers.streaks);

  Future<ApiResult<List<MultiplierCampaign>>> fetchMultipliers() =>
      _get(ApiConstants.multiplierCampaigns, CampaignParsers.multipliers);
}
