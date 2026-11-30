import 'route.dart';
import 'van.dart';

class Driver {
  const Driver({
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

  factory Driver.fromMap(String id, Map<String, dynamic> map) {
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

  String get motoristaId => id;
  bool get temVan => vanId.isNotEmpty;
  bool get temRota => rotaId.isNotEmpty;
  bool get vinculado => temVan && temRota;

  String get vanTitle => '$vanNome – $placa';
  String get rotaSubtitle => 'Rota $rotaCodigo · $origem → $destino';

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

  Driver copyWith({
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
    return Driver(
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

  Driver comVinculo({Van? van, VanRoute? rota}) {
    return copyWith(
      vanId: van?.id ?? '',
      vanNome: van?.nome ?? '',
      placa: van?.placa ?? '',
      rotaId: rota?.id ?? '',
      rotaCodigo: rota?.codigo ?? '',
      origem: rota?.origem ?? '',
      destino: rota?.destino ?? '',
    );
  }
}
