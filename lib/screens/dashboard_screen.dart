import 'package:flutter/material.dart';
import '../listeners/value_listener.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  
  // Función para mostrar el menú deslizable (BottomSheet)
  void _mostrarMenuDeslizante(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que el menú se adapte al contenido
      backgroundColor: Colors.transparent, // Fondo transparente para los bordes redondeados
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: ValueListener.isDarkMode.value ? Colors.grey[900] : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 2)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Se ajusta al tamaño de los elementos
            children: [
              // Indicador visual de arrastre (la rayita gris)
              Container(
                margin: const EdgeInsets.only(top: 15, bottom: 10),
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const Text(
                "Menú Principal",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 10),
              
              // Opciones del Menú (Simulan lo que hacía el SalomonBottomBar)
              _crearOpcionMenu(context, Icons.category, "Categorías", "/categorias_crud", Colors.red),
              _crearOpcionMenu(context, Icons.inventory, "Inventario", "/productos_crud", Colors.orange),
              // Aquí la ruta ajustada a /nueva_venta_datos según tu solicitud
              _crearOpcionMenu(context, Icons.point_of_sale, "Caja (Vender)", "/nueva_venta_datos", Colors.yellow[800]!),
              _crearOpcionMenu(context, Icons.list_alt, "Ventas", "/ventas", Colors.blue),
              _crearOpcionMenu(context, Icons.calendar_month, "Calendario", "/calendario", Colors.green),
              
              const Divider(),
              
              // Botón para cambiar el tema
              ValueListenableBuilder<bool>(
                valueListenable: ValueListener.isDarkMode,
                builder: (context, isDark, child) {
                  return ListTile(
                    leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: Colors.grey),
                    title: const Text("Cambiar Tema"),
                    trailing: Switch(
                      value: isDark,
                      activeColor: Colors.yellowAccent,
                      onChanged: (val) {
                        ValueListener.isDarkMode.value = val;
                      },
                    ),
                  );
                }
              ),
              const SizedBox(height: 20), // Espacio al final
            ],
          ),
        );
      },
    );
  }

  // Método auxiliar para crear las filas del menú más fácilmente
  Widget _crearOpcionMenu(BuildContext context, IconData icono, String titulo, String ruta, Color colorIcono) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorIcono.withOpacity(0.2),
        child: Icon(icono, color: colorIcono),
      ),
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.pop(context); // Cierra el menú primero
        Navigator.pushNamed(context, ruta); // Luego navega a la pantalla
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Oczo POS - Dashboard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red[700],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront, size: 100, color: Colors.yellow[700]),
            const Text("Bienvenido al sistema Oczo", style: TextStyle(fontSize: 24)),
            const SizedBox(height: 10),
            const Text("Usa el menú inferior para navegar", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
      // BOTÓN FLOTANTE QUE ABRE EL MENÚ DESLIZABLE
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarMenuDeslizante(context),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.menu),
        label: const Text("Menú", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}