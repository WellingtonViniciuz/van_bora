import 'admin_route.dart';
import 'admin_vehicle.dart';

class AdminDriver {
  const AdminDriver({
    required this.id,
    required this.nome,
    this.usuario = '',
    this.senha = '',
    this.vanId = '',
    this.vanNome = '',
    this.placa = '',
    this.rotaId = '',
    this.rotaCodigo = '',
    this.origem = '',
    this.destino = '',
  });

  factory AdminDriver.fromMap(String id, Map<String, dynamic> map) {
    return AdminDriver(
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

  final String id;
  final String nome;
  final String usuario;
  final String senha;
  final String vanId;
  final String vanNome;
  final String placa;
  final String rotaId;
  final String rotaCodigo;
  final String origem;
  final String destino;

  bool get temVan => vanId.isNotEmpty;
  bool get temRota => rotaId.isNotEmpty;
  bool get vinculado => temVan && temRota;

  AdminDriver copyWith({
    String? id,
    String? nome,
    String? usuario,
    String? senha,
    String? vanId,
    String? vanNome,
    String? placa,
    String? rotaId,
    String? rotaCodigo,
    String? origem,
    String? destino,
  }) {
    return AdminDriver(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      usuario: usuario ?? this.usuario,
      senha: senha ?? this.senha,
      vanId: vanId ?? this.vanId,
      vanNome: vanNome ?? this.vanNome,
      placa: placa ?? this.placa,
      rotaId: rotaId ?? this.rotaId,
      rotaCodigo: rotaCodigo ?? this.rotaCodigo,
      origem: origem ?? this.origem,
      destino: destino ?? this.destino,
    );
  }

  AdminDriver comVinculo({AdminVehicle? van, AdminRoute? rota}) {
    return copyWith(
      vanId: van?.id ?? '',
      vanNome: van?.vanNome ?? '',
      placa: van?.placa ?? '',
      rotaId: rota?.id ?? '',
      rotaCodigo: rota?.codigo ?? '',
      origem: rota?.origem ?? '',
      destino: rota?.destino ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'usuario': usuario,
        'senha': senha,
        'vanId': vanId,
        'vanNome': vanNome,
        'placa': placa,
        'rotaId': rotaId,
        'rotaCodigo': rotaCodigo,
        'origem': origem,
        'destino': destino,
      };
}
