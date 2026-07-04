import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/realtime/lookup_changed_event.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';

class LookupRealtimeSyncService {
  final LookupCubit _lookupCubit;
  HubConnection? _connection;
  bool _started = false;

  LookupRealtimeSyncService({required LookupCubit lookupCubit})
    : _lookupCubit = lookupCubit;

  Future<void> start() async {
    if (_started) return;
    _started = true;

    final connection = HubConnectionBuilder()
        .withUrl(ApiConstants.lookupHub)
        .withAutomaticReconnect(retryDelays: [2000, 5000, 10000, 30000])
        .build();

    connection.on('LookupChanged', _handleLookupChanged);
    _connection = connection;

    try {
      await connection.start();
    } catch (error, stackTrace) {
      _started = false;
      if (kDebugMode) {
        debugPrint('Lookup realtime sync failed to start: $error');
        debugPrint('$stackTrace');
      }
    }
  }

  Future<void> stop() async {
    final connection = _connection;
    _connection = null;
    _started = false;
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
