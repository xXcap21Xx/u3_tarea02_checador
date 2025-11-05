class Profesor {
  final String nProfesor;
  final String nombre;
  final String carrera;

  Profesor({
    required this.nProfesor,
    required this.nombre,
    required this.carrera,
  });

  Map<String, dynamic> toJSON() {
    return {'nProfesor': nProfesor, 'nombre': nombre, 'carrera': carrera};
  }
}
