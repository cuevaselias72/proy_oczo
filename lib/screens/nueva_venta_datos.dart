import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'categorias_pos.dart';
import 'carrito_screen.dart'; // Para guardar los datos temporalmente

class NuevaVentaDatosScreen extends StatefulWidget {
  const NuevaVentaDatosScreen({super.key});

  @override
  State<NuevaVentaDatosScreen> createState() => _NuevaVentaDatosScreenState();
}

class _NuevaVentaDatosScreenState extends State<NuevaVentaDatosScreen> {
  final conCliente = TextEditingController();
  final conFecha = TextEditingController();
  DateTime? fechaSeleccionada;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Datos del Pedido")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.assignment, size: 80, color: Colors.orange),
            const SizedBox(height: 20),
            TextFormField(
              controller: conCliente,
              decoration: const InputDecoration(
                labelText: "Nombre del Cliente",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person)
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: conFecha,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Fecha de Entrega / Servicio",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today)
              ),
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 3)), // Por defecto 3 días después
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030)
                );
                if (pickedDate != null) {
                  setState(() {
                    fechaSeleccionada = pickedDate;
                    conFecha.text = DateFormat('yyyy-MM-dd').format(pickedDate);
                  });
                }
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50)
              ),
              onPressed: () {
                if (conCliente.text.isEmpty || fechaSeleccionada == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Llena los datos del cliente y la fecha"), backgroundColor: Colors.red)
                  );
                  return;
                }
                
                // Guardamos los datos temporalmente en la clase Carrito
                CarritoScreen.nombreClienteTemporal = conCliente.text;
                CarritoScreen.fechaEntregaTemporal = fechaSeleccionada;

                // REQUERIMIENTO 6: ACTO SEGUIDO MOSTRAR CATEGORÍAS
                Navigator.pushReplacementNamed(context, '/pos');
              },
              child: const Text("Continuar a Elegir Productos", style: TextStyle(fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}