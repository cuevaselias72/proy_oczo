import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/venta_model.dart';

class OczoDB {
  static final nameDB = 'OCZODB';
  static final versionDB = 1;

  static Database? _database;
  Future<Database?> get database async {
    if (_database != null) return _database;
    return _database = await _initDatabase();
  }

  Future<Database?> _initDatabase() async {
    Directory folder = await getApplicationDocumentsDirectory();
    String pathDB = join(folder.path, nameDB); 
    return openDatabase(
      pathDB,
      version: versionDB,
      onConfigure: _onConfigure,
      onCreate: createTables
    );
  }

  static Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tblCategorias(
        idCategoria INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre VARCHAR(50) NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tblProductos(
        idProducto INTEGER PRIMARY KEY AUTOINCREMENT,
        idCategoria INTEGER,
        nombre VARCHAR(50) NOT NULL,
        precio DECIMAL(10,2) NOT NULL,
        FOREIGN KEY (idCategoria) REFERENCES tblCategorias(idCategoria) ON DELETE CASCADE
      )
    ''');

  await db.execute('''
          CREATE TABLE tblVentas(
            idVenta INTEGER PRIMARY KEY AUTOINCREMENT,
            cliente VARCHAR(100) NOT NULL,
            fechaEntrega DATETIME NOT NULL,
            estatus VARCHAR(20) DEFAULT 'Por cumplir', 
            total DECIMAL(10,2) DEFAULT 0.0,
            sincronizado INTEGER DEFAULT 0
          )
        ''');

    await db.execute('''
          CREATE TABLE tblDetalleVenta(
            idDetalle INTEGER PRIMARY KEY AUTOINCREMENT,
            idVenta INTEGER,
            idProducto INTEGER,
            cantidad INTEGER NOT NULL,
            subtotal DECIMAL(10,2) NOT NULL,
            FOREIGN KEY (idVenta) REFERENCES tblVentas(idVenta) ON DELETE CASCADE,
            FOREIGN KEY (idProducto) REFERENCES tblProductos(idProducto)
          )
        ''');
  }

  Future<int> INSERT_VENTA(Map<String, dynamic> data) async{
    var conexion = await database;
    return conexion!.insert('tblVentas', data);
  }

  Future<int> UPDATE_VENTA(Map<String, dynamic> data) async{
    var conexion = await database;
    return conexion!.update('tblVentas', data, where: 'idVenta = ?', whereArgs: [data['idVenta']]);
  }

  Future<List<VentaDAO>> SELECT_VENTAS() async{
    var conexion = await database;
    var res = await conexion!.query('tblVentas');
    return res.map((venta) => VentaDAO.fromMap(venta)).toList();
  }
}