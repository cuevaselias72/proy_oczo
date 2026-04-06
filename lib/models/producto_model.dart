class ProductoDAO {
  int? idProducto;
  int? idCategoria;
  String? nombre;
  double? precio;

  ProductoDAO({this.idProducto, this.idCategoria, this.nombre, this.precio});

  factory ProductoDAO.fromMap(Map<String, dynamic> map) {
    return ProductoDAO(
      idProducto: map['idProducto'],
      idCategoria: map['idCategoria'],
      nombre: map['nombre'],
      precio: map['precio'] != null ? (map['precio'] as num).toDouble() : 0.0,
    );
  }
}