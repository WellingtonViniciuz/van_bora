import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RouteStop {
  const RouteStop({required this.nome, this.posicao});

  final String nome;
  final LatLng? posicao;

  static RouteStop? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final nome = raw['nome'] as String?;
    if (nome == null || nome.trim().isEmpty) return null;
    final posicao = parseLatLng(raw['local']) ?? parseLatLng(raw);
    return RouteStop(nome: nome, posicao: posicao);
  }
}

LatLng? parseLatLng(Object? raw) {
  if (raw is GeoPoint) return LatLng(raw.latitude, raw.longitude);
  if (raw is Map) {
    final lat = raw['lat'] ?? raw['latitude'];
    final lng = raw['lng'] ?? raw['longitude'];
    if (lat is num && lng is num) return LatLng(lat.toDouble(), lng.toDouble());
  }
  if (raw is List && raw.length == 2 && raw[0] is num && raw[1] is num) {
    return LatLng((raw[0] as num).toDouble(), (raw[1] as num).toDouble());
  }
  return null;
}
