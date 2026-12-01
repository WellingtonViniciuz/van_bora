import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vanbora_motorista/admin/infra/models/route_model.dart';
import 'package:vanbora_motorista/core/domain/entities/route.dart';
import 'package:vanbora_motorista/core/domain/entities/route_stop.dart';

void main() {
  group('RouteModel', () {
    test('serializes and restores route stops', () {
      const route = VanRoute(
        id: 'route-1',
        codigo: 'RF01',
        origem: 'Centro',
        destino: 'IFPE',
        paradas: [
          RouteStop(nome: 'Mercado', posicao: LatLng(-8.05, -34.9)),
        ],
      );

      final saved = RouteModel.toMap(route);
      final stop = (saved['paradas'] as List).single as Map<String, dynamic>;
      expect(stop['nome'], 'Mercado');
      expect(stop['local'], isA<GeoPoint>());

      final restored = RouteModel.fromMap(route.id, saved);
      expect(restored.paradas, hasLength(1));
      expect(restored.paradas.single.nome, 'Mercado');
      expect(restored.paradas.single.posicao, const LatLng(-8.05, -34.9));
    });

    test('loads old route documents without stops', () {
      final route = RouteModel.fromMap('route-1', {
        'codigo': 'RF01',
        'origem': 'Centro',
        'destino': 'IFPE',
      });

      expect(route.paradas, isEmpty);
    });

    test('saves stops by name without requiring coordinates', () {
      const route = VanRoute(
        id: 'route-2',
        codigo: 'RF02',
        origem: 'Centro',
        destino: 'IFPE',
        paradas: [RouteStop(nome: 'Mercado')],
      );

      final saved = RouteModel.toMap(route);
      expect(saved['paradas'], [
        {'nome': 'Mercado'}
      ]);

      final restored = RouteModel.fromMap(route.id, saved);
      expect(restored.paradas, hasLength(1));
      expect(restored.paradas.single.nome, 'Mercado');
      expect(restored.paradas.single.posicao, isNull);
      expect(restored.temDadosDeMapa, isFalse);
    });
  });
}
