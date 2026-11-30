import '../app/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/network/api_result.dart';
import '../models/badge_model.dart';

class BadgeService {
  final ApiClient _apiClient;

  BadgeService(this._apiClient);

  Future<ApiResult<BadgesResponse>> fetchBadges() async {
    try {
      final response = await _apiClient.get(ApiConstants.badges);
      return Success(BadgesResponse.fromJson(response));
    } on ApiException catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}
