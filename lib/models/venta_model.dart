class VentaDAO {
  int? idVenta;
  String? cliente;
  String? fechaEntrega; // Ya usamos el nombre correcto
  String? estatus;
  double? total;
  int? sincronizado;

  VentaDAO({this.idVenta, this.cliente, this.fechaEntrega, this.estatus, this.total, this.sincronizado});

  factory VentaDAO.fromMap(Map<String, dynamic> map) {
    return VentaDAO(
      idVenta: map['idVenta'],
      cliente: map['cliente'],
      // El fallback (??) salva la app si lee una base vieja
      fechaEntrega: map['fechaEntrega'] ?? map['fecha'], 
      estatus: map['estatus'],
      total: map['total'] != null ? (map['total'] as num).toDouble() : 0.0,
      sincronizado: map['sincronizado'],
    );
  }
}