import 'package:flutter/material.dart';
import '../database/oczo_db.dart';
import '../listeners/value_listener.dart';

class CrudProductosScreen extends StatefulWidget {
  const CrudProductosScreen({super.key});

  @override
  State<CrudProductosScreen> createState() => _CrudProductosScreenState();
}

class _CrudProductosScreenState extends State<CrudProductosScreen> {
  OczoDB db = OczoDB();
  final conName = TextEditingController();
  final conPrecio = TextEditingController();
  int? categoriaSeleccionada;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventario Oczo", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red[700],
        actions: [
          IconButton(icon: Icon(Icons.add, color: Colors.white), onPressed: () => _showAlert())
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: ValueListener.refreshList,
        builder: (context, value, _) {
          return FutureBuilder<List<Map<String, dynamic>>>(
            future: db.database.then((conn) => conn!.query('tblProductos')),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.red));
              
              var productos = snapshot.data!;

              return GridView.builder(
                padding: EdgeInsets.all(10),
                itemCount: productos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.8
                ),
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.red[700]!, width: 2),
                      borderRadius: BorderRadius.circular(15)
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2, size: 60, color: Colors.yellow[700]),
                        Text(productos[index]['nombre'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text("\$${productos[index]['precio']}", style: TextStyle(color: Colors.green[700], fontSize: 18)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: () {
                                conName.text = productos[index]['nombre'];
                                conPrecio.text = productos[index]['precio'].toString();
                                categoriaSeleccionada = productos[index]['idCategoria'];
                                _showAlert(productos[index]['idProducto']);
                              }, 
                              icon: Icon(Icons.edit, color: Colors.blue)
                            ),
                            IconButton(
                              onPressed: () async {
                                var conexion = await db.database;
                                await conexion!.delete('tblProductos', where: 'idProducto = ?', whereArgs: [productos[index]['idProducto']]);
                                ValueListener.refreshList.value = !ValueListener.refreshList.value;
                              }, 
                              icon: Icon(Icons.delete, color: Colors.red)
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                },
              );
            }
          );
        }
      ),
    );
  }
  void _showAlert([int? idProducto]) async {
    conName.clear(); conPrecio.clear();
    categoriaSeleccionada = null; // Reiniciamos la variable al abrir el modal
    
    // Obtener categorías para el Dropdown
    var conexion = await db.database;
    var cats = await conexion!.query('tblCategorias');

    // 1er BLINDAJE: Si no hay categorías, no podemos crear productos (Integridad Referencial)
    if (cats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("¡Primero debes crear una Categoría!"), backgroundColor: Colors.red)
      );
      return; 
    }

    showDialog(
      context: context, 
      builder: (context) {
        // 2do BLINDAJE: StatefulBuilder permite que el modal se actualice a sí mismo
        // sin necesidad de recargar toda la pantalla del fondo.
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(idProducto == null ? "Nuevo Producto" : "Editar Producto"),
              
              // 3er BLINDAJE: Cambiamos ListView por SingleChildScrollView + Column.
              // Esto evita el ciclo infinito y el crash cuando el teclado empuja la pantalla.
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Para que la columna se adapte al contenido
                  children: [
                    DropdownButtonFormField(
                      hint: const Text("Selecciona Categoría"),
                      value: categoriaSeleccionada,
                      items: cats.map((c) => DropdownMenuItem(
                        value: c['idCategoria'] as int, 
                        child: Text(c['nombre'].toString())
                      )).toList(),
                      onChanged: (val) {
                        // Usamos setStateDialog para que el Dropdown cambie visualmente
                        setStateDialog(() => categoriaSeleccionada = val as int?);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: conName, 
                      decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Nombre")
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: conPrecio, 
                      keyboardType: const TextInputType.numberWithOptions(decimal: true), 
                      decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Precio")
                    ),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
                  onPressed: () async {
                    // 4to BLINDAJE: Evitar que guarden productos vacíos o sin categoría
                    if (categoriaSeleccionada == null || conName.text.isEmpty || conPrecio.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Llena todos los campos"), backgroundColor: Colors.orange)
                      );
                      return;
                    }

                    var data = {
                      'idCategoria': categoriaSeleccionada,
                      'nombre': conName.text,
                      'precio': double.tryParse(conPrecio.text) ?? 0.0
                    };

                    if (idProducto == null) {
                      await conexion?.insert('tblProductos', data);
                    } else {
                      await conexion?.update('tblProductos', data, where: 'idProducto = ?', whereArgs: [idProducto]);
                    }
                    
                    ValueListener.refreshList.value = !ValueListener.refreshList.value;
                    Navigator.pop(context);
                  }, 
                  child: const Text("Guardar")
                )
              ],
            );
          }
        );
      }
    );
  }
}