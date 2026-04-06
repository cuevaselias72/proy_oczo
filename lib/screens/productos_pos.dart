import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges; // ¡IMPORTANTE ESTO!
import '../database/oczo_db.dart';
import '../models/categoria_model.dart';
import '../models/producto_model.dart';
import '../listeners/value_listener.dart';
import 'carrito_screen.dart';

class ProductosPosScreen extends StatefulWidget {
  final CategoriaDAO categoria;
  const ProductosPosScreen({Key? key, required this.categoria}) : super(key: key);

  @override
  _ProductosPosScreenState createState() => _ProductosPosScreenState();
}

class _ProductosPosScreenState extends State<ProductosPosScreen> {
  OczoDB db = OczoDB();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: Text("Bienes: ${widget.categoria.nombre}"),
            floating: true,
            backgroundColor: Colors.red[700],
            foregroundColor: Colors.white,
            // ¡AQUÍ ESTÁ EL BOTÓN DEL CARRITO NUEVO!
            actions: [
              ValueListenableBuilder<int>(
                valueListenable: ValueListener.cartItems,
                builder: (context, items, _) {
                  return badges.Badge(
                    position: badges.BadgePosition.topEnd(top: 0, end: 3),
                    badgeContent: Text(
                      items.toString(), 
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.shopping_cart, size: 28),
                      onPressed: () {
                        Navigator.pushNamed(context, '/carrito');
                      },
                    ),
                  );
                }
              ),
              const SizedBox(width: 10),
            ],
          ),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: db.database.then((conn) => conn!.query('tblProductos', where: 'idCategoria = ?', whereArgs: [widget.categoria.idCategoria])),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
              var productos = snapshot.data!.map((p) => ProductoDAO.fromMap(p)).toList();

              return SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    var prod = productos[index];
                    return Card(
                      color: Colors.yellow[100],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.fastfood, size: 50, color: Colors.orange),
                          Text(prod.nombre!, style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("\$${prod.precio}"),
                          ElevatedButton(
                            onPressed: () {
                              // Agregar a la lista global estática del carrito
                              CarritoScreen.itemsCarrito.add(prod);
                              // Actualizar el Badge
                              ValueListener.cartItems.value = CarritoScreen.itemsCarrito.length;
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${prod.nombre} agregado"), duration: Duration(milliseconds: 500)));
                            },
                            child: Text("Agregar"),
                          )
                        ],
                      ),
                    );
                  },
                  childCount: productos.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}