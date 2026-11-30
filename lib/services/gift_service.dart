import '../app/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/network/api_result.dart';
import '../models/qr_verify_response.dart' show GiftItem;

class GiftService {
  final ApiClient _apiClient;

  GiftService(this._apiClient);

  /// GET /gifts — en yeniden eskiye, en çok 200 hediye.
  Future<ApiResult<List<GiftItem>>> fetchGifts() async {
    try {
      final response = await _apiClient.get(ApiConstants.gifts);
      return Success(parseGifts(response));
    } on ApiException catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  static List<GiftItem> parseGifts(dynamic json) {
    final list = json is Map ? json['gifts'] : null;
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((m) => GiftItem.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }
}
