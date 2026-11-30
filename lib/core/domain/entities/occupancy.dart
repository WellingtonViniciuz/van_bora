enum Occupancy {
  vazia('Vazia', 'vazia'),
  metade('Metade', 'metade'),
  cheia('Cheia', 'cheia');

  const Occupancy(this.label, this.codigo);

  final String label;
  final String codigo;

  static Occupancy? fromCodigo(String? codigo) {
    if (codigo == null) return null;
    for (final o in Occupancy.values) {
      if (o.codigo == codigo) return o;
    }
    return null;
  }
}
