import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sertifikasi/models/user.dart';
import 'package:sertifikasi/models/kue.dart';
import 'package:sertifikasi/models/transaksi.dart';
import 'package:sertifikasi/models/detail_transaksi.dart';
import 'package:sertifikasi/models/struk_detail.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'toko_roti.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username STRING,
        password STRING,
        role STRING
      )
    ''');

    await db.execute('''
      CREATE TABLE kue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_kue STRING,
        harga INTEGER,
        deskripsi TEXT,
        image_path TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER, 
        tanggal DATE,
        total_harga INTEGER,
        latitude TEXT,
        longitude TEXT,
        status TEXT, 
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE detail_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER,
        kue_id INTEGER,
        jumlah INTEGER,
        harga_satuan INTEGER,
        FOREIGN KEY (transaksi_id) REFERENCES transaksi (id),
        FOREIGN KEY (kue_id) REFERENCES kue (id)
      )
    ''');

    await db.rawInsert('''
      INSERT INTO users (username, password, role)
      VALUES ('admin', 'admin123', 'admin')
    ''');
  }

  Future<int> registerPembeli(User user) async {
    final db = await database;

    var existingUser = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [user.username],
    );

    if (existingUser.isNotEmpty) {
      return 0;
    }

    User userPembeli = User(
      username: user.username,
      password: user.password,
      role: 'pembeli',
    );

    return await db.insert('users', userPembeli.toMap());
  }

  Future<User?> login(String username, String password) async {
    final db = await database;
    var res = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (res.isNotEmpty) {
      return User.fromMap(res.first);
    }
    return null;
  }

  // create kue (admin)
  Future<int> createKue(Kue kue) async {
    final db = await database;
    return await db.insert('kue', kue.toMap());
  }

  // Read Kue (pembeli)
  Future<List<Kue>> getAllKue() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('kue');

    return List.generate(maps.length, (i) {
      return Kue.fromMap(maps[i]);
    });
  }

  // Membuat Transaksi Baru (Dipakai Pembeli saat Checkout)
  Future<int> createTransaksi(Transaksi transaksi,
      DetailTransaksi detail) async {
    final db = await database;

    return await db.transaction((txn) async {
      try {
        int transaksiId = await txn.insert('transaksi', transaksi.toMap());

        DetailTransaksi detailWithId = DetailTransaksi(
          transaksiId: transaksiId,
          kueId: detail.kueId,
          jumlah: detail.jumlah,
          hargaSatuan: detail.hargaSatuan,
        );

        await txn.insert('detail_transaksi', detailWithId.toMap());

        return transaksiId;
      } catch (e) {
        print('Error creating transaction: $e');
        return 0;
      }
    });
  }

  Future<List<Transaksi>> getAllTransaksi() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transaksi',
      orderBy: 'id DESC',
    );

    return List.generate(maps.length, (i) {
      return Transaksi.fromMap(maps[i]);
    });
  }

  Future<int> updateStatusTransaksi(int id, String status) async {
    final db = await database;
    return await db.update(
      'transaksi',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  Future<int> updateKue(Kue kue) async {
    final db = await database;
    return await db.update(
      'kue',
      kue.toMap(),
      where: 'id = ?',
      whereArgs: [kue.id],
    );
  }

  // Delete Kue (Dipakai Admin)
  Future<int> deleteKue(int id) async {
    final db = await database;
    return await db.delete(
      'kue',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Transaksi>> getTransaksiByUser(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transaksi',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) {
      return Transaksi.fromMap(maps[i]);
    });
  }

  Future<Transaksi?> getTransaksiById(int transaksiId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transaksi',
      where: 'id = ?',
      whereArgs: [transaksiId],
    );
    if (maps.isNotEmpty) {
      return Transaksi.fromMap(maps.first);
    }
    return null;
  }

  Future<List<StrukDetailModel>> getDetailForStruk(int transaksiId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT D.jumlah, D.harga_satuan, K.nama_kue
      FROM detail_transaksi D
      JOIN kue K ON D.kue_id = K.id
      WHERE D.transaksi_id = ?
    ''', [transaksiId]);

    return List.generate(maps.length, (i) {
      return StrukDetailModel.fromMap(maps[i]);
    });
  }
}