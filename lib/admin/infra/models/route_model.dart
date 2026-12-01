import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/entities/route.dart';
import '../../../core/domain/entities/route_stop.dart';

class RouteModel {
  static VanRoute fromMap(String id, Map<String, dynamic> map) {
    return VanRoute(
      id: id,
      codigo: map['codigo'] as String? ?? '',
      origem: map['origem'] as String? ?? '',
      destino: map['destino'] as String? ?? '',
      intervaloMinutos: (map['intervaloMinutos'] as num?)?.toInt() ?? 30,
      paradas: (map['paradas'] as List?)
              ?.map(RouteStop.tryParse)
              .whereType<RouteStop>()
              .toList() ??
          const [],
    );
  }

  static Map<String, dynamic> toMap(VanRoute route) => {
        'codigo': route.codigo,
        'origem': route.origem,
        'destino': route.destino,
        'intervaloMinutos': route.intervaloMinutos,
        'paradas': route.paradas
            .map((stop) => {
                  'nome': stop.nome,
                  if (stop.posicao != null)
                    'local': GeoPoint(
                      stop.posicao!.latitude,
                      stop.posicao!.longitude,
                    ),
                })
            .toList(),
      };
}
