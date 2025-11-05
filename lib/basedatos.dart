import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:u3_tarea02_checador/models/modeloHorario.dart';
import 'package:u3_tarea02_checador/models/modeloMateria.dart';
import 'package:u3_tarea02_checador/models/modeloProfesor.dart';
import 'package:u3_tarea02_checador/models/modeloAsistencia.dart';

class DB {
  static Future<Database> _conectarDB() async {
    return openDatabase(
      join(await getDatabasesPath(), "checadorMaestros.db"),
      version: 1,
      onConfigure: (db) {
        return db.execute("PRAGMA foreign_keys = ON");
      },
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE materia(nMateria TEXT PRIMARY KEY, descripcion TEXT)",
        );
        await db.execute(
          "CREATE TABLE profesor(nProfesor TEXT PRIMARY KEY, nombre TEXT, carrera TEXT)",
        );
        await db.execute(
          "CREATE TABLE horario("
          "nHorario INTEGER PRIMARY KEY AUTOINCREMENT, "
          "nProfesor TEXT, "
          "nMateria TEXT, "
          "hora TEXT, "
          "edificio TEXT, "
          "salon TEXT, "
          "FOREIGN KEY (nProfesor) REFERENCES profesor(nProfesor) ON DELETE CASCADE ON UPDATE CASCADE, "
          "FOREIGN KEY (nMateria) REFERENCES materia(nMateria) ON DELETE CASCADE ON UPDATE CASCADE"
          ")",
        );
        await db.execute(
          "CREATE TABLE asistencia("
          "idAsistencia INTEGER PRIMARY KEY AUTOINCREMENT, "
          "nHorario INTEGER, "
          "fecha TEXT, "
          "asistencia BOOLEAN, "
          "FOREIGN KEY (nHorario) REFERENCES horario(nHorario) ON DELETE CASCADE ON UPDATE CASCADE"
          ")",
        );
      },
    );
  }

  static Future<int> insertarMateria(Materia m) async {
    Database db = await _conectarDB();
    return await db.insert("materia", m.toJSON());
  }

  static Future<int> insertarProfesor(Profesor p) async {
    Database db = await _conectarDB();
    return await db.insert("profesor", p.toJSON());
  }

  static Future<int> insertarHorario(Horario h) async {
    Database db = await _conectarDB();
    return await db.insert("horario", h.toJSON());
  }

  static Future<int> insertarAsistencia(Asistencia a) async {
    Database db = await _conectarDB();
    return await db.insert("asistencia", a.toJSON());
  }

  static Future<List<Materia>> mostrarMaterias() async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> temp = await db.query("materia");
    return List.generate(temp.length, (contador) {
      return Materia(
        nMateria: temp[contador]["nMateria"],
        descripcion: temp[contador]["descripcion"],
      );
    });
  }

  static Future<List<Profesor>> mostrarProfesores() async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> temp = await db.query("profesor");
    return List.generate(temp.length, (contador) {
      return Profesor(
        nProfesor: temp[contador]["nProfesor"],
        nombre: temp[contador]["nombre"],
        carrera: temp[contador]["carrera"],
      );
    });
  }

  static Future<List<Horario>> mostrarHorarios() async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> temp = await db.query("horario");
    return List.generate(temp.length, (contador) {
      return Horario(
        nHorario: temp[contador]["nHorario"],
        nProfesor: temp[contador]["nProfesor"],
        nMateria: temp[contador]["nMateria"],
        hora: temp[contador]["hora"],
        edificio: temp[contador]["edificio"],
        salon: temp[contador]["salon"],
      );
    });
  }

  static Future<List<Asistencia>> mostrarAsistencias() async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> temp = await db.query("asistencia");
    return List.generate(temp.length, (contador) {
      return Asistencia(
        idAsistencia: temp[contador]["idAsistencia"],
        nHorario: temp[contador]["nHorario"],
        fecha: temp[contador]["fecha"],
        asistencia: temp[contador]["asistencia"],
      );
    });
  }

  static Future<void> eliminarMateria(String nMateria) async {
    Database db = await _conectarDB();
    await db.delete("materia", where: "nMateria = ?", whereArgs: [nMateria]);
  }

  static Future<void> eliminarProfesor(String nProfesor) async {
    Database db = await _conectarDB();
    await db.delete("profesor", where: "nProfesor = ?", whereArgs: [nProfesor]);
  }

  static Future<void> eliminarHorario(int nHorario) async {
    Database db = await _conectarDB();
    await db.delete("horario", where: "nHorario = ?", whereArgs: [nHorario]);
  }

  static Future<void> eliminarAsistencia(int idAsistencia) async {
    Database db = await _conectarDB();
    await db.delete(
      "asistencia",
      where: "idAsistencia = ?",
      whereArgs: [idAsistencia],
    );
  }

  static Future<void> actualizarMateria(Materia m) async {
    Database db = await _conectarDB();
    await db.update(
      "materia",
      m.toJSON(),
      where: "nMateria = ?",
      whereArgs: [m.nMateria],
    );
  }

  static Future<void> actualizarProfesor(Profesor p) async {
    Database db = await _conectarDB();
    await db.update(
      "profesor",
      p.toJSON(),
      where: "nProfesor = ?",
      whereArgs: [p.nProfesor],
    );
  }

  static Future<void> actualizarHorario(Horario h) async {
    Database db = await _conectarDB();
    await db.update(
      "horario",
      h.toJSON(),
      where: "nHorario = ?",
      whereArgs: [h.nHorario],
    );
  }

  static Future<void> actualizarAsistencia(Asistencia a) async {
    Database db = await _conectarDB();
    await db.update(
      "asistencia",
      a.toJSON(),
      where: "idAsistencia = ?",
      whereArgs: [a.idAsistencia],
    );
  }

  static Future<List<Profesor>> getProfesoresPorHorario(
    String hora,
    String edificio,
  ) async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT P.nProfesor, P.nombre, P.carrera '
      'FROM profesor P '
      'JOIN horario H ON P.nProfesor = H.nProfesor '
      'WHERE H.hora = ? AND H.edificio = ?',
      [hora, edificio],
    );
    return List.generate(maps.length, (i) {
      return Profesor(
        nProfesor: maps[i]['nProfesor'],
        nombre: maps[i]['nombre'],
        carrera: maps[i]['carrera'],
      );
    });
  }

  static Future<List<Profesor>> getProfesoresPorFecha(String fecha) async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT P.nProfesor, P.nombre, P.carrera '
      'FROM profesor P '
      'JOIN horario H ON P.nProfesor = H.nProfesor '
      'JOIN asistencia A ON H.nHorario = A.nHorario '
      'WHERE A.fecha = ? AND A.asistencia = 1',
      [fecha],
    );

    return List.generate(maps.length, (i) {
      return Profesor(
        nProfesor: maps[i]['nProfesor'],
        nombre: maps[i]['nombre'],
        carrera: maps[i]['carrera'],
      );
    });
  }

  static Future<List<Map<String, dynamic>>>
  getReporteAsistenciasCompleto() async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT '
      '  A.fecha, '
      '  A.asistencia, '
      '  P.nombre AS profesor, '
      '  M.descripcion AS materia, '
      '  H.hora, '
      '  H.edificio, '
      '  H.salon '
      'FROM asistencia A '
      'JOIN horario H ON A.nHorario = H.nHorario '
      'JOIN profesor P ON H.nProfesor = P.nProfesor '
      'JOIN materia M ON H.nMateria = M.nMateria '
      'ORDER BY A.fecha DESC',
    );
    return maps;
  }

  static String _getFechaHoy() {
    return DateTime.now().toIso8601String().substring(0, 10);
  }

  static Future<List<Map<String, dynamic>>>
  getHorariosCompletosParaHoy() async {
    Database db = await _conectarDB();
    final String fechaHoy = _getFechaHoy();

    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
      SELECT
        H.nHorario, H.hora, H.edificio, H.salon,
        P.nombre AS profesorNombre,
        M.descripcion AS materiaDescripcion,
        A.asistencia,
        A.idAsistencia
      FROM horario H
      JOIN profesor P ON H.nProfesor = P.nProfesor
      JOIN materia M ON H.nMateria = M.nMateria
      LEFT JOIN asistencia A ON H.nHorario = A.nHorario AND A.fecha = ?
      ORDER BY H.hora
      ''',
      [fechaHoy],
    );

    return maps;
  }

  static Future<List<Map<String, dynamic>>> getHorariosCompletos() async {
    Database db = await _conectarDB();
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT
        H.nHorario, H.hora, H.edificio, H.salon,
        P.nombre AS profesorNombre,
        M.descripcion AS materiaDescripcion,
        H.nProfesor, 
        H.nMateria
      FROM horario H
      JOIN profesor P ON H.nProfesor = P.nProfesor
      JOIN materia M ON H.nMateria = M.nMateria
      ORDER BY P.nombre, H.hora
      ''');
    return maps;
  }
}
