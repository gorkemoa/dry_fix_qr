import 'package:flutter/foundation.dart';
import '../core/network/api_result.dart';
import '../core/utils/logger.dart';
import '../models/referral_model.dart';
import '../services/referral_service.dart';

class ReferralViewModel extends ChangeNotifier {
  final ReferralService _service;

  ReferralViewModel(this._service);

  ReferralSummary? _summary;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isApplying = false;
  String? _applyError;

  ReferralSummary? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isApplying => _isApplying;
  String? get applyError => _applyError;

  Future<void> fetch() async {
    _isLoading = _summary == null;
    _errorMessage = null;
    notifyListeners();

    final result = await _service.fetchSummary();
    if (result is Success<ReferralSummary>) {
      _summary = result.data;
    } else if (result is Failure<ReferralSummary>) {
      _errorMessage = result.errorMessage;
      Logger.error('ReferralViewModel: fetch failed', _errorMessage ?? '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Başarılıysa API mesajını döner, değilse null (hata [applyError]'da).
  Future<String?> applyCode(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) {
      _applyError = 'Davet kodunu yaz.';
      notifyListeners();
      return null;
    }

    _isApplying = true;
    _applyError = null;
    notifyListeners();

    final result = await _service.applyCode(trimmed);
    String? message;
    if (result is Success<ReferralApplyResult>) {
      message = result.data.message.isNotEmpty
          ? result.data.message
          : 'Davet kodu eklendi.';
      await fetch();
    } else if (result is Failure<ReferralApplyResult>) {
      _applyError = result.errorMessage;
    }

    _isApplying = false;
    notifyListeners();
    return message;
  }

  void clearApplyError() {
    if (_applyError == null) return;
    _applyError = null;
    notifyListeners();
  }
}
