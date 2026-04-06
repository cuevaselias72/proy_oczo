class DetalleVentaDAO {
  int? idDetalle;
  int? idVenta;
  int? idProducto;
  int? cantidad;
  double? subtotal;

  DetalleVentaDAO({
    this.idDetalle,
    this.idVenta,
    this.idProducto,
    this.cantidad,
    this.subtotal,
  });

  factory DetalleVentaDAO.fromMap(Map<String, dynamic> map) {
    return DetalleVentaDAO(
      idDetalle: map['idDetalle'],
      idVenta: map['idVenta'],
      idProducto: map['idProducto'],
      cantidad: map['cantidad'],
      subtotal: map['subtotal'] != null ? (map['subtotal'] as num).toDouble() : 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'idVenta': idVenta,
      'idProducto': idProducto,
      'cantidad': cantidad,
      'subtotal': subtotal,
    };
  }
}