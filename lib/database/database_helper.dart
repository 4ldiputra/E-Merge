import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/user_model.dart';
import '../model/patient_model.dart';
import '../model/medical_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('emerge.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNull = 'TEXT';
    const intType = 'INTEGER NOT NULL';

    // Tabel Users
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        username $textType,
        password $textType,
        profesi $textType,
        role $textType
      )
    ''');

    // Tabel Patients
    await db.execute('''
      CREATE TABLE patients (
        id $idType,
        rm_number $textType,
        nama $textType,
        usia $intType,
        jenis_kelamin $textType,
        perkiraan_umur $textTypeNull,
        lokasi_ditemukan $textTypeNull,
        waktu_ditemukan $textTypeNull,
        identitas_pengantar $textTypeNull,
        created_at $textType
      )
    ''');

    // Tabel Medical Records
    await db.execute('''
      CREATE TABLE medical_records (
        id $idType,
        patient_id $intType,
        triage $textType,
        diagnosis $textType,
        petugas $textType,
        anamnesa $textTypeNull,
        foto_path $textTypeNull,
        created_at $textType,
        FOREIGN KEY (patient_id) REFERENCES patients (id)
      )
    ''');

    // Insert default users
    await db.insert('users', {
      'username': 'dokter',
      'password': '123456',
      'profesi': 'Dokter IGD',
      'role': 'Dokter'
    });

    await db.insert('users', {
      'username': 'perawat',
      'password': '123456',
      'profesi': 'Perawat IGD',
      'role': 'Perawat'
    });

    await db.insert('users', {
      'username': 'rekammedis',
      'password': '123456',
      'profesi': 'Rekam Medis',
      'role': 'Rekam Medis'
    });
  }

  // User CRUD
  Future<User?> login(String username, String password) async {
    final db = await instance.database;
    final results = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (results.isNotEmpty) {
      return User.fromJson(results.first);
    }
    return null;
  }

  Future<int> createUser(User user) async {
    final db = await instance.database;
    return await db.insert('users', user.toJson());
  }

  // Patient CRUD
  Future<int> createPatient(Patient patient) async {
    final db = await instance.database;
    return await db.insert('patients', patient.toJson());
  }

  Future<List<Patient>> getAllPatients() async {
    final db = await instance.database;
    final results = await db.query('patients', orderBy: 'created_at DESC');
    return results.map((json) => Patient.fromJson(json)).toList();
  }

  Future<List<Patient>> getPatientsByDateRange(
      DateTime start, DateTime end) async {
    final db = await instance.database;
    final results = await db.query(
      'patients',
      where: 'created_at BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'created_at DESC',
    );
    return results.map((json) => Patient.fromJson(json)).toList();
  }

  Future<Patient?> getPatientByRmNumber(String rmNumber) async {
    final db = await instance.database;
    final results = await db.query(
      'patients',
      where: 'rm_number = ?',
      whereArgs: [rmNumber],
    );

    if (results.isNotEmpty) {
      return Patient.fromJson(results.first);
    }
    return null;
  }

  Future<Patient?> getPatientByName(String nama) async {
    final db = await instance.database;
    final results = await db.query(
      'patients',
      where: 'nama LIKE ?',
      whereArgs: ['%$nama%'],
    );

    if (results.isNotEmpty) {
      return Patient.fromJson(results.first);
    }
    return null;
  }

  Future<int> deletePatient(int id) async {
  final db = await instance.database;
  // Hapus medical records terkait dulu (karena ada FOREIGN KEY)
  await db.delete(
    'medical_records',
    where: 'patient_id = ?',
    whereArgs: [id],
  );
  // Baru hapus pasiennya
  return await db.delete(
    'patients',
    where: 'id = ?',
    whereArgs: [id],
  );
}

  // Medical Record CRUD
  Future<int> createMedicalRecord(MedicalRecord record) async {
    final db = await instance.database;
    return await db.insert('medical_records', record.toJson());
  }

  Future<List<MedicalRecord>> getMedicalRecordsByPatient(int patientId) async {
    final db = await instance.database;
    final results = await db.query(
      'medical_records',
      where: 'patient_id = ?',
      whereArgs: [patientId],
      orderBy: 'created_at DESC',
    );
    return results.map((json) => MedicalRecord.fromJson(json)).toList();
  }

  Future<List<MedicalRecord>> getAllMedicalRecords() async {
    final db = await instance.database;
    final results =
        await db.query('medical_records', orderBy: 'created_at DESC');
    return results.map((json) => MedicalRecord.fromJson(json)).toList();
  }

  Future<int> updatePatient(Patient patient) async {
  final db = await instance.database;
  return await db.update(
    'patients',
    patient.toJson(),
    where: 'id = ?',
    whereArgs: [patient.id],
  );
}

Future<int> updateMedicalRecord(MedicalRecord record) async {
  final db = await instance.database;
  return await db.update(
    'medical_records',
    record.toJson(),
    where: 'id = ?',
    whereArgs: [record.id],
  );
}

Future<int> deleteMedicalRecord(int id) async {
  final db = await instance.database;
  return await db.delete(
    'medical_records',
    where: 'id = ?',
    whereArgs: [id],
  );
}

  // Statistics
  Future<Map<String, int>> getTriageStatistics(
      DateTime start, DateTime end) async {
    final db = await instance.database;

    final results = await db.rawQuery('''
      SELECT triage, COUNT(*) as count
      FROM medical_records
      WHERE created_at BETWEEN ? AND ?
      GROUP BY triage
    ''', [start.toIso8601String(), end.toIso8601String()]);

    Map<String, int> stats = {
      'Merah': 0,
      'Kuning': 0,
      'Hijau': 0,
      'Hitam': 0,
    };

    for (var row in results) {
      final triage = row['triage'] as String;
      final count = row['count'] as int;
      stats[triage] = count;
    }

    return stats;
  }

  Future<int> getTotalPatients(DateTime start, DateTime end) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count
      FROM patients
      WHERE created_at BETWEEN ? AND ?
    ''', [start.toIso8601String(), end.toIso8601String()]);

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
