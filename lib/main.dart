import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:oczo/firebase_options.dart';
import 'package:oczo/screens/nueva_venta_datos.dart';

import 'listeners/value_listener.dart';
import 'services/notification_service.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/crud_categorias.dart';
import 'screens/crud_productos.dart';
import 'screens/categorias_pos.dart';
import 'screens/carrito_screen.dart';

import 'screens/lista_ventas_screen.dart';
import 'screens/calendario_ventas_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.init();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ValueListener.isDarkMode,
      builder: (context, isDark, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Oczo POS',
          theme: isDark
              ? ThemeData.dark().copyWith(
                  primaryColor: Colors.red[900],
                  appBarTheme: AppBarTheme(backgroundColor: Colors.red[900]),
                  floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.yellow[700]),
                )
              : ThemeData.light().copyWith(
                  primaryColor: Colors.red[700],
                  appBarTheme: AppBarTheme(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
                  colorScheme: ColorScheme.light(
                    primary: Colors.red[700]!,
                    secondary: Colors.yellowAccent,
                  ),
                  floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.yellowAccent),
                ),
          initialRoute: '/login',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/dash': (context) => const DashboardScreen(),
            '/categorias_crud': (context) => const CrudCategoriasScreen(),
            '/productos_crud': (context) => const CrudProductosScreen(),
            '/pos': (context) => CategoriasPosScreen(),
            '/carrito': (context) => CarritoScreen(),
            '/nueva_venta_datos': (context) => const NuevaVentaDatosScreen(),
            '/ventas': (context) => ListaVentasScreen(),
            '/calendario': (context) => CalendarioVentasScreen(),
          },
        );
      },
    );
  }
}