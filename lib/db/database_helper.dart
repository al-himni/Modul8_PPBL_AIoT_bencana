import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/pembacaan_sensor.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'aiot_peringatan_dini.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pembacaan_sensor (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            jenis_sensor TEXT NOT NULL,
            nilai REAL NOT NULL,
            lokasi_pos TEXT NOT NULL,
            waktu TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> tambahPembacaan(PembacaanSensor pembacaan) async {
    final db = await database;

    return db.insert('pembacaan_sensor', pembacaan.toMap());
  }

  // READ
  Future<List<PembacaanSensor>> ambilSemuaPembacaan() async {
    final db = await database;

    final hasil = await db.query('pembacaan_sensor', orderBy: 'id DESC');

    return hasil.map((baris) => PembacaanSensor.fromMap(baris)).toList();
  }

  // READ: pembacaan terbaru dari setiap jenis sensor
  Future<List<PembacaanSensor>> ambilPembacaanTerbaru() async {
    final semua = await ambilSemuaPembacaan();

    final Map<String, PembacaanSensor> terbaru = {};

    for (final data in semua) {
      terbaru.putIfAbsent(data.jenisSensor, () => data);
    }

    return terbaru.values.toList();
  }

  // UPDATE
  Future<int> ubahPembacaan(PembacaanSensor pembacaan) async {
    final db = await database;

    return db.update(
      'pembacaan_sensor',
      pembacaan.toMap(),
      where: 'id = ?',
      whereArgs: [pembacaan.id],
    );
  }

  // DELETE
  Future<int> hapusPembacaan(int id) async {
    final db = await database;

    return db.delete('pembacaan_sensor', where: 'id = ?', whereArgs: [id]);
  }
}
