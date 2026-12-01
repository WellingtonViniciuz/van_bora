import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'route_stop.dart';

class VanRoute {
  const VanRoute({
    required this.id,
    required this.codigo,
    required this.origem,
    required this.destino,
    this.intervaloMinutos = 30,
    this.paradas = const [],
    this.trajeto = const [],
  });

  final String id;
  final String codigo;
  final String origem;
  final String destino;
  final int intervaloMinutos;
  final List<RouteStop> paradas;
  final List<LatLng> trajeto;

  String get titulo => codigo.isEmpty ? 'Rota' : codigo;
  String get percurso => '$origem → $destino';

  List<LatLng> get linhaNoMapa => trajeto.length >= 2
      ? trajeto
      : paradas.map((p) => p.posicao).whereType<LatLng>().toList();

  bool get temDadosDeMapa =>
      linhaNoMapa.length >= 2 ||
      paradas.any((parada) => parada.posicao != null);

  bool corresponde(String busca) {
    final termo = busca.trim().toLowerCase();
    if (termo.isEmpty) return true;
    return codigo.toLowerCase().contains(termo) ||
        origem.toLowerCase().contains(termo) ||
        destino.toLowerCase().contains(termo) ||
        paradas.any((p) => p.nome.toLowerCase().contains(termo));
  }

  VanRoute copyWith({
    String? id,
    String? codigo,
    String? origem,
    String? destino,
    int? intervaloMinutos,
    List<RouteStop>? paradas,
    List<LatLng>? trajeto,
  }) {
    return VanRoute(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      origem: origem ?? this.origem,
      destino: destino ?? this.destino,
      intervaloMinutos: intervaloMinutos ?? this.intervaloMinutos,
      paradas: paradas ?? this.paradas,
      trajeto: trajeto ?? this.trajeto,
    );
  }
}
