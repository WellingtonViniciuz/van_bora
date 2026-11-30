class Trip {
  const Trip({
    required this.id,
    required this.vanId,
    required this.motoristaId,
    required this.rotaId,
    this.status = 'ativa',
    this.iniciadaEm,
    this.encerradaEm,
  });

  final String id;
  final String vanId;
  final String motoristaId;
  final String rotaId;
  final String status;
  final DateTime? iniciadaEm;
  final DateTime? encerradaEm;
}
