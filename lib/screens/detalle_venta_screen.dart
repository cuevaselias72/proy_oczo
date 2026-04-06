import 'package:flutter/material.dart';
import '../database/oczo_db.dart';
import '../models/venta_model.dart';
import '../listeners/value_listener.dart';

class DetalleVentaScreen extends StatefulWidget {
  final VentaDAO venta;
  const DetalleVentaScreen({super.key, required this.venta});

  @override
  State<DetalleVentaScreen> createState() => _DetalleVentaScreenState();
}

class _DetalleVentaScreenState extends State<DetalleVentaScreen> {
  OczoDB db = OczoDB();
  String? estatusActual;

  @override
  void initState() {
    super.initState();
    estatusActual = widget.venta.estatus;
  }

  // Consulta JOIN para traer los nombres de los productos que están en esta venta
  Future<List<Map<String, dynamic>>> _obtenerDetalles() async {
    var conexion = await db.database;
    String query = '''
      SELECT d.cantidad, d.subtotal, p.nombre 
      FROM tblDetalleVenta d 
      INNER JOIN tblProductos p ON d.idProducto = p.idProducto 
      WHERE d.idVenta = ?
    ''';
    return await conexion!.rawQuery(query, [widget.venta.idVenta]);
  }

  Future<void> _actualizarEstatus(String nuevoEstatus) async {
    var conexion = await db.database;
    await conexion!.update(
      'tblVentas', 
      {'estatus': nuevoEstatus, 'sincronizado': 0}, // Ponemos sincronizado en 0 para que se vuelva a subir el cambio a Firebase
      where: 'idVenta = ?', 
      whereArgs: [widget.venta.idVenta]
    );
    
    setState(() => estatusActual = nuevoEstatus);
    ValueListener.refreshList.value = !ValueListener.refreshList.value; // Para que se actualice la lista de atrás
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Estatus actualizado a $nuevoEstatus"), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Venta #${widget.venta.idVenta}", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red[700],
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // CABECERA DE LA VENTA
          Container(
            padding: EdgeInsets.all(20),
            color: Colors.yellow[100],
            child: Column(
              children: [
                Text("Total cobrado: \$${widget.venta.total}", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red[800])),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Estatus del Pedido:", style: TextStyle(fontSize: 16)),
                    DropdownButton<String>(
                      value: estatusActual,
                      items: ['Por cumplir', 'Completado', 'Cancelado'].map((String valor) {
                        return DropdownMenuItem<String>(
                          value: valor,
                          child: Text(valor, style: TextStyle(fontWeight: FontWeight.bold)),
                        );
                      }).toList(),
                      onChanged: (String? nuevoValor) {
                        if (nuevoValor != null) _actualizarEstatus(nuevoValor);
                      },
                    ),
                  ],
                )
              ],
            ),
          ),
          
          // LISTA DE PRODUCTOS COMPRADOS
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _obtenerDetalles(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                if (snapshot.data!.isEmpty) return Center(child: Text("No hay detalles"));

                var detalles = snapshot.data!;
                return ListView.builder(
                  itemCount: detalles.length,
                  itemBuilder: (context, index) {
                    var item = detalles[index];
                    return ListTile(
                      leading: CircleAvatar(backgroundColor: Colors.red[100], child: Text("${item['cantidad']}x", style: TextStyle(color: Colors.red[900]))),
                      title: Text(item['nombre']),
                      trailing: Text("\$${item['subtotal']}"),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}