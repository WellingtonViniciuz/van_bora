import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/driver_assignment.dart';
import '../../core/domain/entities/occupancy.dart';
import '../models/pending_event.dart';
import '../services/motorista_services.dart';

class MotoristaOperationController extends ChangeNotifier {
  MotoristaOperationController({
    required this.assignment,
    required this.services,
    this.activeTripId,
  });

  final DriverAssignment assignment;
  final MotoristaServices services;
  final String? activeTripId;

  StreamSubscription<bool>? _connectionSubscription;
  StreamSubscription<Position>? _gpsSubscription;
  String? _tripId;
  Occupancy? _occupancy;
  bool _online = true;
  bool _busy = false;
  bool _disposed = false;
  String? _message;

  bool get isOnline => _online;
  bool get isTripActive => _tripId != null;
  bool get isBusy => _busy;
  Occupancy? get occupancy => _occupancy;
  String? get message => _message;

  Future<void> init() async {
    _online = await services.connectivity.isOnline();
    _connectionSubscription = services.connectivity.onChanged.listen((online) {
      _online = online;
      _notify();
    });
    if (activeTripId != null && activeTripId!.isNotEmpty) {
      _tripId = activeTripId;
      try {
        final allowed = await services.location.ensurePermission();
        if (allowed) {
          _listenToLocation();
        } else {
          _message = 'A rota continua ativa. Ative o GPS para voltar a enviar localização.';
        }
      } catch (e) {
        _message = 'Não foi possível reativar a localização: $e';
      }
    }
    _notify();
  }

  Future<void> startTrip() async {
    if (isTripActive || _busy) return;
    _setBusy(true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _message = 'O GPS está desativado. Ative a localização no aparelho.';
        _setBusy(false);
        return;
      }
      final allowed = await services.location.ensurePermission();
      if (!allowed) {
        _message = 'Permita o acesso à localização para iniciar a rota.';
        _setBusy(false);
        return;
      }
      _message = null;
      _tripId = '${assignment.vanId}_${DateTime.now().millisecondsSinceEpoch}';
      await _record(EventType.iniciarRota, _baseData());
      _listenToLocation();
    } catch (e) {
      _message = 'Erro ao iniciar rota: $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<void> endTrip() async {
    if (!isTripActive || _busy) return;
    _setBusy(true);
    await _gpsSubscription?.cancel();
    _gpsSubscription = null;
    await _record(EventType.encerrarRota, _baseData());
    _tripId = null;
    _occupancy = null;
    _setBusy(false);
  }

  Future<void> setOccupancy(Occupancy value) async {
    if (_busy) return;
    _occupancy = value;
    _notify();
    await _record(EventType.lotacao, {..._baseData(), 'lotacao': value.codigo});
  }

  void _onPosition(Position position) {
    if (!isTripActive) return;
    _record(
      EventType.localizacao,
      {..._baseData(), 'lat': position.latitude, 'lng': position.longitude},
      at: position.timestamp,
    );
  }

  void _listenToLocation() {
    _gpsSubscription = services.location.positions().listen(
      _onPosition,
      onError: (_) {
        _message = 'Sem sinal de GPS. Verifique a localização do aparelho.';
        _notify();
      },
    );
  }

  /// Offline-first: grava localmente primeiro e tenta enviar em seguida.
  Future<void> _record(EventType type, Map<String, dynamic> data, {DateTime? at}) async {
    await services.store.add(PendingEvent(type: type, data: data, at: at));
    await services.sync.flush();
  }

  Map<String, dynamic> _baseData() => {
        'tripId': _tripId,
        'vanId': assignment.vanId,
        'motoristaId': assignment.motoristaId,
        'rotaId': assignment.rotaId,
      };

  void _setBusy(bool value) {
    _busy = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _connectionSubscription?.cancel();
    _gpsSubscription?.cancel();
    super.dispose();
  }
}
