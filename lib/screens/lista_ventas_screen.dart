import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'package:intl/intl.dart';
import '../../listeners/value_listener.dart';
import '../../database/oczo_db.dart';
import '../../models/venta_model.dart';
import 'detalle_venta_screen.dart'; 

class ListaVentasScreen extends StatefulWidget {
  @override
  State<ListaVentasScreen> createState() => _ListaVentasScreenState();
}

class _ListaVentasScreenState extends State<ListaVentasScreen> {
  OczoDB? oczoDB;
  String _filtroActual = 'Todos'; 

  @override
  void initState() {
    super.initState();
    oczoDB = OczoDB();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: ValueListener.refreshList,
        builder: (context, value, _) {
          return FutureBuilder<List<VentaDAO>>(
            future: oczoDB!.SELECT_VENTAS(), 
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text("Error al cargar ventas"));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.red));

              var ventasFiltradas = snapshot.data!.where((venta) {
                if (_filtroActual == 'Todos') return true;
                return venta.estatus == _filtroActual;
              }).toList();

              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    title: const Text("Gestor Oczo", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.red[700],
                    floating: true,
                    pinned: true,
                    actions: [
                      ValueListenableBuilder<int>(
                        valueListenable: ValueListener.cartItems,
                        builder: (context, items, _) {
                          return badges.Badge(
                            position: badges.BadgePosition.topEnd(top: -2, end: 3),
                            badgeContent: Text(items.toString(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                            child: IconButton(
                              icon: const Icon(Icons.shopping_cart, color: Colors.white),
                              onPressed: () => Navigator.pushNamed(context, '/carrito'),
                            ),
                          );
                        }
                      ),
                      const SizedBox(width: 15),
                    ],
                  ),

                  SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                      child: Row(
                        children: ['Todos', 'Por cumplir', 'Completado', 'Cancelado'].map((filtro) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(filtro),
                              selected: _filtroActual == filtro,
                              selectedColor: Colors.yellow[600],
                              checkmarkColor: Colors.black,
                              onSelected: (bool selected) {
                                setState(() => _filtroActual = filtro);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        var venta = ventasFiltradas[index];
                        
                        String fechaFormateada = "Sin fecha";
                        if (venta.fechaEntrega != null) {
                          fechaFormateada = DateFormat('dd/MM/yyyy').format(DateTime.parse(venta.fechaEntrega!));
                        }

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          elevation: 2,
                          child: ListTile(
                            leading: _getIconoEstatus(venta.estatus ?? 'Por cumplir'),
                            title: Text(
                              "Venta #${venta.idVenta}",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text("Total: \$${venta.total}", style: const TextStyle(color: Colors.black87)),
                                Text(
                                  "Fecha: $fechaFormateada",
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetalleVentaScreen(venta: venta),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      childCount: ventasFiltradas.length,
                    ),
                  ),
                ],
              );
            }
          );
        }
      ),
    );
  }

  Widget _getIconoEstatus(String estatus) {
    switch (estatus) {
      case 'Por cumplir': 
        return const Icon(Icons.access_time_filled, color: Colors.green);
      case 'Completado': 
        return Container(
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey)),
          child: const Icon(Icons.check_circle, color: Colors.white),
        );
      case 'Cancelado': 
        return const Icon(Icons.cancel, color: Colors.red);
      default: 
        return const Icon(Icons.help_outline, color: Colors.blue);
    }
  }
}