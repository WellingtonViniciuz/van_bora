import '../../../core/domain/entities/driver.dart';

class DriverModel {
  static Driver fromMap(String id, Map<String, dynamic> map) {
    return Driver(
      id: id,
      nome: map['nome'] as String? ?? '',
      usuario: map['usuario'] as String? ?? '',
      senha: map['senha'] as String? ?? '',
      vanId: map['vanId'] as String? ?? '',
      vanNome: map['vanNome'] as String? ?? '',
      placa: map['placa'] as String? ?? '',
      rotaId: map['rotaId'] as String? ?? '',
      rotaCodigo: map['rotaCodigo'] as String? ?? '',
      origem: map['origem'] as String? ?? '',
      destino: map['destino'] as String? ?? '',
    );
  }

  static Map<String, dynamic> toMap(Driver driver) => {
        'nome': driver.nome,
        'usuario': driver.usuario,
        'senha': driver.senha,
        'vanId': driver.vanId,
        'vanNome': driver.vanNome,
        'placa': driver.placa,
        'rotaId': driver.rotaId,
        'rotaCodigo': driver.rotaCodigo,
        'origem': driver.origem,
        'destino': driver.destino,
      };
}
