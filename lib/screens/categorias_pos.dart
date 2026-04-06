import 'package:flutter/material.dart';
import '../database/oczo_db.dart'; // Tu BD renombrada
import '../models/categoria_model.dart';
import 'productos_pos.dart';

class CategoriasPosScreen extends StatefulWidget {
  @override
  _CategoriasPosScreenState createState() => _CategoriasPosScreenState();
}

class _CategoriasPosScreenState extends State<CategoriasPosScreen> {
  OczoDB db = OczoDB();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Selecciona una Categoría")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // Asumiendo que creaste un método SELECT_CATEGORIAS en tu oczo_db.dart
        future: db.database.then((conn) => conn!.query('tblCategorias')),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          
          var categorias = snapshot.data!.map((c) => CategoriaDAO.fromMap(c)).toList();

          return ListView.builder(
            itemCount: categorias.length,
            itemBuilder: (context, index) {
              return Card(
                child: ListTile(
                  leading: Icon(Icons.category, color: Colors.red),
                  title: Text(categorias[index].nombre!),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductosPosScreen(categoria: categorias[index]),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}