class CategoriaDAO {
  int? idCategoria;
  String? nombre;

  CategoriaDAO({this.idCategoria, this.nombre});

  factory CategoriaDAO.fromMap(Map<String, dynamic> map) {
    return CategoriaDAO(
      idCategoria: map['idCategoria'],
      nombre: map['nombre'],
    );
  }
}