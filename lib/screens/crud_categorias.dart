import 'package:flutter/material.dart';
import '../database/oczo_db.dart';
import '../listeners/value_listener.dart';

class CrudCategoriasScreen extends StatefulWidget {
  const CrudCategoriasScreen({super.key});

  @override
  State<CrudCategoriasScreen> createState() => _CrudCategoriasScreenState();
}

class _CrudCategoriasScreenState extends State<CrudCategoriasScreen> {
  OczoDB db = OczoDB();
  final conName = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Categorías Oczo", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red[700],
        actions: [
          IconButton(
            onPressed: () => _showAlert(), 
            icon: Icon(Icons.add_circle, color: Colors.yellowAccent, size: 30)
          )
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: ValueListener.refreshList,
        builder: (context, value, _) {
          return FutureBuilder<List<Map<String, dynamic>>>(
            future: db.database.then((conn) => conn!.query('tblCategorias')),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Colors.red));
              
              var categorias = snapshot.data!;
              
              return ListView.builder(
                itemCount: categorias.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: EdgeInsets.all(8),
                    color: Colors.white,
                    elevation: 3,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.yellow[600],
                        child: Icon(Icons.fastfood, color: Colors.red),
                      ),
                      title: Text(categorias[index]['nombre'], style: TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              conName.text = categorias[index]['nombre'];
                              _showAlert(categorias[index]['idCategoria']);
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(categorias[index]['idCategoria'], categorias[index]['nombre']),
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        }
      ),
    );
  }

  void _showAlert([int? idCategoria]) {
    conName.clear();
    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: Text(idCategoria == null ? "Nueva Categoría" : "Editar Categoría"),
        content: TextFormField(
          controller: conName,
          decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Nombre de Categoría"),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow[700], foregroundColor: Colors.black),
            onPressed: () async {
              var conexion = await db.database;
              if (idCategoria == null) {
                await conexion!.insert('tblCategorias', {'nombre': conName.text});
              } else {
                await conexion!.update('tblCategorias', {'nombre': conName.text}, where: 'idCategoria = ?', whereArgs: [idCategoria]);
              }
              ValueListener.refreshList.value = !ValueListener.refreshList.value;
              Navigator.pop(context);
            }, 
            child: Text("Guardar")
          )
        ],
      )
    );
  }

  void _confirmDelete(int id, String nombre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Validar acción"),
        content: Text("¿Desea eliminar la categoría $nombre?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("No")),
          TextButton(
            onPressed: () async {
              var conexion = await db.database;
              await conexion!.delete('tblCategorias', where: 'idCategoria = ?', whereArgs: [id]);
              ValueListener.refreshList.value = !ValueListener.refreshList.value;
              Navigator.pop(context);
            }, 
            child: Text("Sí", style: TextStyle(color: Colors.red))
          ),
        ],
      )
    );
  }
}