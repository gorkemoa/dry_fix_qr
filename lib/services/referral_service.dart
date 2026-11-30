import '../app/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/network/api_result.dart';
import '../models/referral_model.dart';

class ReferralService {
  final ApiClient _apiClient;

  ReferralService(this._apiClient);

  Future<ApiResult<ReferralSummary>> fetchSummary() async {
    try {
      final response = await _apiClient.get(ApiConstants.referral);
      return Success(ReferralSummary.fromJson(response));
    } on ApiException catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  /// Arkadaşın davet kodunu uygular. Başarısızlıkta (422/429) API'nin
  /// kullanıcıya gösterilebilir Türkçe `message` metni döner.
  Future<ApiResult<ReferralApplyResult>> applyCode(String code) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.referralApply,
        data: {'code': code},
      );
      return Success(ReferralApplyResult.fromJson(response));
    } on ApiException catch (e) {
      if (e.statusCode == 429) {
        return const Failure('Çok fazla deneme yaptın. Biraz sonra tekrar dene.');
      }
      return Failure(e.message);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}
