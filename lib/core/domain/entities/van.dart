import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'occupancy.dart';
import 'route.dart';
import 'trip.dart';

enum VanStatus {
  emRota('Em rota', 'em_rota'),
  disponivel('Parada', 'disponivel'),
  indisponivel('Fora de operação', 'indisponivel');

  const VanStatus(this.label, this.codigo);

  final String label;
  final String codigo;

  static VanStatus fromCodigo(String? codigo) => switch (codigo) {
        'em_rota' => VanStatus.emRota,
        'disponivel' || null || '' => VanStatus.disponivel,
        _ => VanStatus.indisponivel,
      };
}

class Van {
  const Van({
    required this.id,
    required this.nome,
    required this.placa,
    this.status = VanStatus.disponivel,
    this.capacidade = 15,
    this.lotacao,
    this.lotacaoEm,
    this.posicao,
    this.posicaoEm,
    this.localizacaoEm,
    this.motoristaNome,
    this.rota,
    this.viagem,
  });

  static const statusDisponivel = 'disponivel';
  static const statusEmRota = 'em_rota';
  static const statusIndisponivel = 'indisponivel';

  final String id;
  final String nome;
  final String placa;
  final VanStatus status;
  final int capacidade;
  final Occupancy? lotacao;
  final DateTime? lotacaoEm;
  final LatLng? posicao;
  final DateTime? posicaoEm;
  final DateTime? localizacaoEm;
  final String? motoristaNome;
  final VanRoute? rota;
  final Trip? viagem;

  String get vanNome => nome;
  bool get emOperacao => viagem != null || status == VanStatus.emRota;
  bool get emRota => status == VanStatus.emRota;
  bool get indisponivel => status == VanStatus.indisponivel;
  bool get temPosicao => posicao != null;
  String get titulo => nome.isEmpty ? 'Van' : nome;
  String get statusTexto => emOperacao ? VanStatus.emRota.label : status.label;
  String get statusLabel => switch (status) {
        VanStatus.emRota => 'Em rota',
        VanStatus.indisponivel => 'Indisponível',
        _ => 'Disponível',
      };

  Van copyWith({
    String? id,
    String? nome,
    String? vanNome,
    String? placa,
    VanStatus? status,
    int? capacidade,
    Occupancy? lotacao,
    DateTime? lotacaoEm,
    LatLng? posicao,
    DateTime? posicaoEm,
    DateTime? localizacaoEm,
    String? motoristaNome,
    VanRoute? rota,
    Trip? viagem,
  }) {
    return Van(
      id: id ?? this.id,
      nome: nome ?? vanNome ?? this.nome,
      placa: placa ?? this.placa,
      status: status ?? this.status,
      capacidade: capacidade ?? this.capacidade,
      lotacao: lotacao ?? this.lotacao,
      lotacaoEm: lotacaoEm ?? this.lotacaoEm,
      posicao: posicao ?? this.posicao,
      posicaoEm: posicaoEm ?? this.posicaoEm,
      localizacaoEm: localizacaoEm ?? this.localizacaoEm,
      motoristaNome: motoristaNome ?? this.motoristaNome,
      rota: rota ?? this.rota,
      viagem: viagem ?? this.viagem,
    );
  }
}
