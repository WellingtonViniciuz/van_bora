import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/driver_assignment.dart';
import '../models/queue_entry.dart';
import '../services/motorista_remote_service.dart';

class MotoristaQueueController extends ChangeNotifier {
  MotoristaQueueController({
    required this.assignment,
    required MotoristaRemoteService remote,
  })  : _remote = remote {
    _subscription = _remote.watchQueue(assignment.rotaId).listen(_onEntries, onError: _onError);
  }

  final DriverAssignment assignment;
  final MotoristaRemoteService _remote;
  StreamSubscription<List<QueueEntry>>? _subscription;

  bool _loaded = false;
  QueuePosition? _position;
  String? _activeTripId;
  bool _hasActiveTrip = false;
  String? _error;
  bool _disposed = false;

  bool get loaded => _loaded;
  QueuePosition? get position => _position;
  String? get activeTripId => _activeTripId;
  bool get hasActiveTrip => _hasActiveTrip;
  bool get canResumeTrip => _activeTripId != null && _activeTripId!.isNotEmpty;
  String? get error => _error;
  bool get isFirst => _position?.position == 1;

  void _onEntries(List<QueueEntry> entries) async {
    QueueEntry? activeEntry;
    for (final entry in entries) {
      if (entry.motoristaId == assignment.motoristaId && entry.emRota) {
        activeEntry = entry;
        break;
      }
    }
    if (activeEntry != null) {
      _position = null;
      _activeTripId = activeEntry.tripId;
      _hasActiveTrip = true;
      _loaded = true;
      _error = null;
      notifyListeners();
      if (_activeTripId == null) {
        try {
          final tripId = await _remote.findActiveTripId(assignment);
          if (!_disposed && _hasActiveTrip && _activeTripId == null) {
            _activeTripId = tripId;
            if (tripId == null) {
              _error = 'Não foi possível localizar o identificador da rota em andamento.';
            }
            notifyListeners();
          }
        } catch (_) {
          if (!_disposed) {
            _error = 'Não foi possível recuperar a rota em andamento. Verifique a conexão.';
            notifyListeners();
          }
        }
      }
      return;
    }

    _activeTripId = null;
    _hasActiveTrip = false;
    _position = QueuePosition.find(entries, assignment.motoristaId);
    if (_position == null && !_loaded) {
      // Auto-insere o motorista na fila caso ainda não esteja cadastrado na collection
      await _remote.joinQueue(assignment);
    }
    _loaded = true;
    _error = null;
    notifyListeners();
  }

  void _onError(Object error) {
    _loaded = true;
    _error = 'Não foi possível atualizar a fila. Verifique a conexão.';
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
