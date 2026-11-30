import 'package:flutter/foundation.dart';
import '../core/network/api_result.dart';
import '../core/utils/logger.dart';
import '../models/badge_model.dart';
import '../services/badge_service.dart';

class BadgeViewModel extends ChangeNotifier {
  final BadgeService _service;

  BadgeViewModel(this._service);

  BadgesResponse? _data;
  bool _isLoading = false;
  String? _errorMessage;

  BadgesResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetch() async {
    _isLoading = _data == null;
    _errorMessage = null;
    notifyListeners();

    final result = await _service.fetchBadges();
    if (result is Success<BadgesResponse>) {
      _data = result.data;
    } else if (result is Failure<BadgesResponse>) {
      _errorMessage = result.errorMessage;
      Logger.error('BadgeViewModel: fetch failed', _errorMessage ?? '');
    }

    _isLoading = false;
    notifyListeners();
  }
}
