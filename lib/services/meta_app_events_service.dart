import 'package:flutter/foundation.dart';
import 'package:facebook_app_events/facebook_app_events.dart';

import '../core/utils/logger.dart';

class MetaAppEventsService {
  static final FacebookAppEvents _facebookAppEvents = FacebookAppEvents();
  static bool _configured = false;

  static Future<void> logAppOpen() async {
    await _configure();
    await _logEvent('app_open');
  }

  /// iOS 14.5+ için ATT izni sonucuna göre ATE (AdvertiserTrackingEnabled)
  /// bayrağını Facebook SDK'ya bildirir. İzin verildiyse true gönderilmeli ki
  /// olaylar Meta tarafından ATE=True olarak işlensin.
  static Future<void> setAdvertiserTracking({required bool enabled}) async {
    await _configure();
    await _run(
      'Meta AdvertiserTracking ($enabled)',
      () => _facebookAppEvents.setAdvertiserTracking(enabled: enabled),
    );
  }

  static Future<void> logCompletedRegistration({
    String registrationMethod = 'app',
  }) async {
    await _configure();
    await _logEvent(
      'completed_registration',
      parameters: {'registration_method': registrationMethod},
    );
  }

  static Future<void> _configure() async {
    if (_configured) return;

    await _run(
      'Meta AutoLogAppEventsEnabled',
      () => _facebookAppEvents.setAutoLogAppEventsEnabled(true),
    );
    await _run(
      'Meta AdvertiserIdCollectionEnabled',
      () => _facebookAppEvents.setAdvertiserIdCollectionEnabled(true),
    );
    if (kDebugMode) {
      await _run(
        'Meta DebugLoggingEnabled',
        () => _facebookAppEvents.setDebugLoggingEnabled(true),
      );
    }

    _configured = true;
  }

  static Future<void> _logEvent(
    String name, {
    Map<String, dynamic>? parameters,
  }) async {
    await _run(
      'Meta App Event: $name',
      () => _facebookAppEvents.logEvent(name: name, parameters: parameters),
    );
    await _run('Meta App Events Flush', () => _facebookAppEvents.flush());
  }

  static Future<void> _run(String label, Future<void> Function() action) async {
    try {
      await action();
      Logger.debug('$label sent');
    } catch (error, stackTrace) {
      Logger.error('$label failed', error, stackTrace);
    }
  }
}
