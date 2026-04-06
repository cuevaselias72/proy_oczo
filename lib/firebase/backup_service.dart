import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';
import '../database/oczo_db.dart';

class BackupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final OczoDB _db = OczoDB();

  Future<void> sincronizarVentasSiEsNecesario() async {
    final conexion = await _db.database;
    
    var countResult = await conexion!.rawQuery("SELECT COUNT(*) as count FROM tblVentas WHERE sincronizado = 0");
    int pendientes = Sqflite.firstIntValue(countResult) ?? 0;

    if (pendientes >= 10) {
      var ventasASubir = await conexion.query('tblVentas', where: 'sincronizado = 0');
      
      WriteBatch batch = _firestore.batch();
      List<int> idsActualizados = [];

      for (var venta in ventasASubir) {
        DocumentReference docRef = _firestore.collection('ventas_oczo_backup').doc();
        batch.set(docRef, venta);
        idsActualizados.add(venta['idVenta'] as int);
      }

      try {
        await batch.commit();
        
        for (int id in idsActualizados) {
          await conexion.update('tblVentas', {'sincronizado': 1}, where: 'idVenta = ?', whereArgs: [id]);
        }
        print("Backup realizado exitosamente en Firebase");
      } catch (e) {
        print("Error al sincronizar: $e");
      }
    }
  }
}