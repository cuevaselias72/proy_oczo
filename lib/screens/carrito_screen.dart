import 'package:flutter/material.dart';
import '../database/oczo_db.dart';
import '../models/producto_model.dart';
import '../listeners/value_listener.dart';
import '../firebase/backup_service.dart';
import '../services/notification_service.dart'; // IMPORTANTE: Agregamos el servicio de alarmas

class CarritoScreen extends StatefulWidget {
  // Manejamos el carrito en memoria para que sea rápido y fácil de acceder
  static List<ProductoDAO> itemsCarrito = [];
  
  // VARIABLES NUEVAS: Para guardar los datos que pedimos antes de vender
  static String? nombreClienteTemporal;
  static DateTime? fechaEntregaTemporal;

  @override
  _CarritoScreenState createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  OczoDB db = OczoDB();
  BackupService backupService = BackupService();

  double get _total => CarritoScreen.itemsCarrito.fold(0, (sum, item) => sum + (item.precio ?? 0));

  Future<void> _terminarVenta() async {
    if (CarritoScreen.itemsCarrito.isEmpty) return;

    var conexion = await db.database;
    
    // 1. Crear la venta maestra usando los datos temporales
    int idVenta = await conexion!.insert('tblVentas', {
      'cliente': CarritoScreen.nombreClienteTemporal ?? 'Cliente General',
      'fechaEntrega': CarritoScreen.fechaEntregaTemporal?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'estatus': 'Por cumplir',
      'total': _total,
      'sincronizado': 0 // Para nuestro backup
    });

    // 2. Insertar los detalles del carrito
    for (var prod in CarritoScreen.itemsCarrito) {
      await conexion!.insert('tblDetalleVenta', {
        'idVenta': idVenta,
        'idProducto': prod.idProducto,
        'cantidad': 1, 
        'subtotal': prod.precio
      });
    }

    // 3. REQUERIMIENTO 13: ¡Lanzar la alarma!
    if (CarritoScreen.fechaEntregaTemporal != null) {
      await NotificationService.programarAlarma(idVenta, CarritoScreen.fechaEntregaTemporal!);
    }

    // 4. Limpiar todo y notificar a la UI
    setState(() {
      CarritoScreen.itemsCarrito.clear();
      CarritoScreen.nombreClienteTemporal = null; // Limpiamos la variable
      CarritoScreen.fechaEntregaTemporal = null;  // Limpiamos la variable
      ValueListener.cartItems.value = 0;
      ValueListener.refreshList.value = !ValueListener.refreshList.value; // Refresca las ventas
    });

    // OPCIONAL: Intentar subir a Firebase si ya hay 10 ventas pendientes
    backupService.sincronizarVentasSiEsNecesario();

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Venta Cobrada en el Oczo!"), backgroundColor: Colors.green));
    
    // Cerramos el carrito y la pantalla de categorías para regresar al menú
    Navigator.pop(context); 
    Navigator.pop(context); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Carrito Oczo", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red[700],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // CABECERA CON DATOS DEL CLIENTE
          if (CarritoScreen.nombreClienteTemporal != null)
            Container(
              padding: const EdgeInsets.all(15),
              color: Colors.grey[200],
              width: double.infinity,
              child: Text(
                "Pedido para: ${CarritoScreen.nombreClienteTemporal}",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[800]),
              ),
            ),
            
          Expanded(
            child: ListView.builder(
              itemCount: CarritoScreen.itemsCarrito.length,
              itemBuilder: (context, index) {
                var item = CarritoScreen.itemsCarrito[index];
                return ListTile(
                  leading: const Icon(Icons.fastfood, color: Colors.orange),
                  title: Text(item.nombre!),
                  trailing: Text("\$${item.precio}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  onTap: () {
                    setState(() {
                      CarritoScreen.itemsCarrito.removeAt(index);
                      ValueListener.cartItems.value = CarritoScreen.itemsCarrito.length;
                    });
                  },
                  subtitle: Text("Toca para eliminar", style: TextStyle(color: Colors.red[300], fontSize: 12)),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.yellowAccent,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, -2))]
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total: \$${_total.toStringAsFixed(2)}", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red[800])),
                ElevatedButton.icon(
                  onPressed: CarritoScreen.itemsCarrito.isEmpty ? null : _terminarVenta, 
                  icon: const Icon(Icons.point_of_sale),
                  label: const Text("Cobrar", style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}