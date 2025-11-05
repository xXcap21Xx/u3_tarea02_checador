class Materia {
  final String? nMateria;
  final String descripcion;

  Materia({this.nMateria, required this.descripcion});
  Map<String, dynamic> toJSON() {
    final Map<String, dynamic> data = {
      'nMateria': nMateria,
      'descripcion': descripcion,
    };
    if (nMateria != null) {
      data['nMateria'] = nMateria;
    }
    return data;
  }
}
