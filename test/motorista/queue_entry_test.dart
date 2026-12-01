import 'package:flutter_test/flutter_test.dart';
import 'package:vanbora_motorista/motorista/models/queue_entry.dart';

void main() {
  group('QueueEntry', () {
    test('reads the active trip id from Firestore data', () {
      final entry = QueueEntry.fromMap('driver-1', {
        'vanNome': 'Van 1',
        'motoristaNome': 'Motorista',
        'status': 'em_rota',
        'ordem': 1,
        'tripId': 'trip-1',
      });

      expect(entry.emRota, isTrue);
      expect(entry.tripId, 'trip-1');
    });

    test('keeps active drivers out of the waiting queue position', () {
      final position = QueuePosition.find(
        const [
          QueueEntry(
            motoristaId: 'driver-1',
            vanNome: 'Van 1',
            motoristaNome: 'Motorista',
            status: 'em_rota',
            ordem: 1,
            tripId: 'trip-1',
          ),
          QueueEntry(
            motoristaId: 'driver-2',
            vanNome: 'Van 2',
            motoristaNome: 'Outro motorista',
            status: 'aguardando',
            ordem: 2,
          ),
        ],
        'driver-1',
      );

      expect(position, isNull);
    });

    test('recognizes a completed route as eligible to rejoin', () {
      final entry = QueueEntry.fromMap('driver-1', {
        'vanNome': 'Van 1',
        'motoristaNome': 'Motorista',
        'status': 'concluida',
        'ordem': 1,
      });

      expect(entry.rotaConcluida, isTrue);
      expect(entry.aguardando, isFalse);
    });
  });
}
