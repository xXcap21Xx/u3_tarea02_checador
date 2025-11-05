class Horario {
  final int? nHorario;
  final String nProfesor;
  final String nMateria;
  final String hora;
  final String edificio;
  final String salon;

  Horario({
    this.nHorario,
    required this.nProfesor,
    required this.nMateria,
    required this.hora,
    required this.edificio,
    required this.salon,
  });

  Map<String, dynamic> toJSON() {
    final Map<String, dynamic> data = {
      'nHorario': nHorario,
      'nProfesor': nProfesor,
      'nMateria': nMateria,
      'hora': hora,
      'edificio': edificio,
      'salon': salon,
    };
    if (nHorario != null) {
      data['nHorario'] = nHorario;
    }
    return data;
  }
}
