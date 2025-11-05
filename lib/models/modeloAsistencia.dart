class Asistencia {
  final int? idAsistencia;
  final int nHorario;
  final String fecha;
  final bool asistencia;

  Asistencia({
    this.idAsistencia,
    required this.nHorario,
    required this.fecha,
    required this.asistencia,
  });
  Map<String, dynamic> toJSON() {
    final Map<String, dynamic> data = {
      'idAsistencia': idAsistencia,
      'nHorario': nHorario,
      'fecha': fecha,
      'asistencia': asistencia,
    };
    if (idAsistencia != null) {
      data['idAsistencia'] = idAsistencia;
    }
    return data;
  }
}
