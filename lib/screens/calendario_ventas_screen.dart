import 'package:flutter/material.dart';
import 'package:oczo/listeners/value_listener.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../database/oczo_db.dart';
import '../../models/venta_model.dart';
// ¡NUEVO IMPORT! Para poder abrir el detalle
import 'detalle_venta_screen.dart';

class CalendarioVentasScreen extends StatefulWidget {
  @override
  _CalendarioVentasScreenState createState() => _CalendarioVentasScreenState();
}

class _CalendarioVentasScreenState extends State<CalendarioVentasScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  OczoDB oczoDB = OczoDB();
  Map<DateTime, List<VentaDAO>> _ventasPorDia = {};

  @override
  void initState() {
    super.initState();
    _cargarVentas();
  }

  Future<void> _cargarVentas() async {
    var lista = await oczoDB.SELECT_VENTAS();
    Map<DateTime, List<VentaDAO>> mapeo = {};
    for (var venta in lista) {
      // PROTECCIÓN: Si por alguna razón no hay fecha, usa la de hoy para no crashear
      String fechaString = venta.fechaEntrega ?? DateTime.now().toIso8601String();
      DateTime fecha = DateTime.parse(fechaString); 
      
      DateTime fechaNormalizada = DateTime(fecha.year, fecha.month, fecha.day);
      if (mapeo[fechaNormalizada] == null) mapeo[fechaNormalizada] = [];
      mapeo[fechaNormalizada]!.add(venta);
    }
    setState(() => _ventasPorDia = mapeo);
  }

  List<VentaDAO> _getVentasDelDia(DateTime day) {
    DateTime normalizedDay = DateTime(day.year, day.month, day.day);
    return _ventasPorDia[normalizedDay] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Calendario Oczo", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red[700],
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: ValueListenableBuilder(
        // Escuchamos cambios para repintar el calendario si cancelamos una venta
        valueListenable: ValueListener.refreshList,
        builder: (context, value, _) {
          // Recargamos silenciosamente cuando hay cambios
          _cargarVentas(); 
          
          return TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getVentasDelDia,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _mostrarModal(selectedDay, _getVentasDelDia(selectedDay));
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return SizedBox();
                return ListView.builder(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    var venta = events[index] as VentaDAO;
                    Color dotColor = Colors.green; // Por cumplir
                    if (venta.estatus == 'Cancelado') dotColor = Colors.red;
                    if (venta.estatus == 'Completado') dotColor = Colors.white;

                    return Container(
                      margin: const EdgeInsets.only(top: 40.0, left: 1, right: 1),
                      width: 8.0, height: 8.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle, color: dotColor,
                        border: Border.all(color: Colors.grey), // Borde para que se vea el blanco
                      ),
                    );
                  },
                );
              },
            ),
          );
        }
      ),
    );
  }

  void _mostrarModal(DateTime date, List<VentaDAO> ventas) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.9,
          child: Column(
            children: [
              AppBar(
                title: Text("Ventas del día"),
                automaticallyImplyLeading: false,
                actions: [IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.pop(context))],
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: ventas.length,
                  itemBuilder: (context, index) => ListTile(
                    title: Text("Venta #${ventas[index].idVenta}"),
                    subtitle: Text(ventas[index].estatus!),
                    trailing: Text("\$${ventas[index].total}"),
                    // ¡NUEVO onTap! Abre la pantalla de detalle y cierra el modal
                    onTap: () {
                      Navigator.pop(context); // Cerramos el modal de abajo
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetalleVentaScreen(venta: ventas[index]),
                        ),
                      );
                    },
                  )
                )
              )
            ],
          ),
        );
      },
    );
  }
}