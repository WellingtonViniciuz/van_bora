import '../../../core/domain/entities/van.dart';
import '../../models/admin_time.dart';

class VanModel {
  static Van fromMap(String id, Map<String, dynamic> map) {
    return Van(
      id: id,
      nome: map['vanNome'] as String? ?? '',
      placa: map['placa'] as String? ?? '',
      capacidade: (map['capacidade'] as num?)?.toInt() ?? 15,
      status: VanStatus.fromCodigo(map['status'] as String?),
      localizacaoEm: adminDateTime(map['localizacaoEm']),
    );
  }

  static Map<String, dynamic> toMap(Van van) => {
        'vanNome': van.nome,
        'placa': van.placa,
        'capacidade': van.capacidade,
        'status': van.status.codigo,
      };
}
