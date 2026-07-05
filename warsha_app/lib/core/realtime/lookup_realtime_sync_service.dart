import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/realtime/lookup_changed_event.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';

class LookupRealtimeSyncService {
  static const _initialRetryDelays = [2000, 5000, 10000, 30000];

  final LookupCubit _lookupCubit;
  HubConnection? _connection;
  bool _started = false;
  bool _stopped = false;

  LookupRealtimeSyncService({required LookupCubit lookupCubit})
    : _lookupCubit = lookupCubit;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _stopped = false;

    final connection = HubConnectionBuilder()
        .withUrl(
          ApiConstants.lookupHub,
          options: HttpConnectionOptions(requestTimeout: 15000),
        )
        .withAutomaticReconnect(retryDelays: _initialRetryDelays)
        .build();

    connection.on('LookupChanged', _handleLookupChanged);
    connection.onclose(({error}) {
      if (!_stopped) _scheduleReconnect(connection);
    });
    _connection = connection;

    await _connect(connection, attempt: 0);
  }

  Future<void> _connect(HubConnection connection, {required int attempt}) async {
    try {
      await connection.start();
    } catch (error, stackTrace) {
      debugPrint('Lookup realtime sync failed to start: $error');
      debugPrint('$stackTrace');
      if (!_stopped) _scheduleReconnect(connection, attempt: attempt);
    }
  }

  void _scheduleReconnect(HubConnection connection, {int attempt = 0}) {
    if (_stopped || connection != _connection) return;
    final delayMs =
        _initialRetryDelays[attempt.clamp(0, _initialRetryDelays.length - 1)];
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (_stopped || connection != _connection) return;
      unawaited(_connect(connection, attempt: attempt + 1));
    });
  }

  Future<void> stop() async {
    final connection = _connection;
    _connection = null;
    _started = false;
    _stopped = true;
    connection?.off('LookupChanged');
    await connection?.stop();
  }

  void _handleLookupChanged(List<Object?>? arguments) {
    final payload = arguments?.isNotEmpty == true ? arguments!.first : null;
    if (payload is! Map) return;

    final event = LookupChangedEvent.fromJson(
      payload.map((key, value) => MapEntry(key.toString(), value)),
    );

    unawaited(_lookupCubit.applyRealtimeChange(event));
  }
}
