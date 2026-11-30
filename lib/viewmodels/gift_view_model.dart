import 'package:flutter/foundation.dart';
import '../core/network/api_result.dart';
import '../core/utils/logger.dart';
import '../models/qr_verify_response.dart' show GiftItem;
import '../services/gift_service.dart';

class GiftViewModel extends ChangeNotifier {
  final GiftService _service;

  GiftViewModel(this._service);

  List<GiftItem>? _gifts;
  bool _isLoading = false;
  String? _errorMessage;

  List<GiftItem>? get gifts => _gifts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetch() async {
    _isLoading = _gifts == null;
    _errorMessage = null;
    notifyListeners();

    final result = await _service.fetchGifts();
    if (result is Success<List<GiftItem>>) {
      _gifts = result.data;
    } else if (result is Failure<List<GiftItem>>) {
      _errorMessage = result.errorMessage;
      Logger.error('GiftViewModel: fetch failed', _errorMessage ?? '');
    }

    _isLoading = false;
    notifyListeners();
  }
}
