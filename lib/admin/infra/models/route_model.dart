import '../../../core/domain/entities/route.dart';

class RouteModel {
  static VanRoute fromMap(String id, Map<String, dynamic> map) {
    return VanRoute(
      id: id,
      codigo: map['codigo'] as String? ?? '',
      origem: map['origem'] as String? ?? '',
      destino: map['destino'] as String? ?? '',
      intervaloMinutos: (map['intervaloMinutos'] as num?)?.toInt() ?? 30,
    );
  }

  static Map<String, dynamic> toMap(VanRoute route) => {
        'codigo': route.codigo,
        'origem': route.origem,
        'destino': route.destino,
        'intervaloMinutos': route.intervaloMinutos,
      };
}
