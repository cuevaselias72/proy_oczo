import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(initializationSettings);
  }

  static Future<void> solicitarPermisos() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  static Future<void> programarAlarma(int idVenta, DateTime fechaEntrega) async {
    await solicitarPermisos();

    final DateTime fechaAlarma = DateTime.now().add(const Duration(seconds: 10));

    if (fechaAlarma.isBefore(DateTime.now())) {
      print("La fecha para la alarma ya expiró.");
      return;
    }

    try {
      await _notificationsPlugin.zonedSchedule(
        idVenta,
        '¡Atención Oczo!',
        'El servicio/pedido #$idVenta está a 2 días de vencer. ¡Prepáralo!',
        tz.TZDateTime.from(fechaAlarma, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'oczo_alertas', 
            'Alertas de Pedidos Oczo', 
            channelDescription: 'Recordatorios de 2 días para ventas o servicios',
            importance: Importance.max,
            priority: Priority.high,
            color: Color(0xFFD32F2F), 
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
      print("¡Alarma programada con éxito! Sonará en 10 segundos.");
    } catch (e) {
      print("Error al programar la alarma: $e");
    }
  }
}