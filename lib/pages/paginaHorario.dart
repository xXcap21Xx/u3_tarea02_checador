import 'package:flutter/material.dart';
import 'package:u3_tarea02_checador/models/modeloHorario.dart';
import 'package:u3_tarea02_checador/models/modeloProfesor.dart';
import 'package:u3_tarea02_checador/models/modeloMateria.dart';
import 'package:u3_tarea02_checador/basedatos.dart';

class paginaHorarios extends StatefulWidget {
  const paginaHorarios({Key? key}) : super(key: key);

  @override
  State<paginaHorarios> createState() => _paginaHorariosState();
}

class _paginaHorariosState extends State<paginaHorarios> {
  late Future<List<Map<String, dynamic>>> _listaHorarios;
  List<Profesor> _listaProfesores = [];
  List<Materia> _listaMaterias = [];

  final _horaController = TextEditingController();
  final _edificioController = TextEditingController();
  final _salonController = TextEditingController();

  String? _profesorSeleccionado;
  String? _materiaSeleccionada;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _actualizarListaHorarios();
    _cargarListasDropdowns();
  }

  void _actualizarListaHorarios() {
    setState(() {
      _listaHorarios = DB.getHorariosCompletos();
    });
  }

  void _cargarListasDropdowns() async {
    final profesores = await DB.mostrarProfesores();
    final materias = await DB.mostrarMaterias();
    setState(() {
      _listaProfesores = profesores;
      _listaMaterias = materias;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _listaHorarios,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay horarios registrados.'));
          }

          final horarios = snapshot.data!;
          return ListView.builder(
            itemCount: horarios.length,
            itemBuilder: (context, index) {
              final horario = horarios[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  isThreeLine: true,
                  title: Text(horario['materiaDescripcion']),
                  subtitle: Text(
                    "${horario['profesorNombre']}\n"
                        "${horario['hora']} - Ed: ${horario['edificio']}, Sal: ${horario['salon']}",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          _mostrarFormulario(horario: horario);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _eliminarHorario(horario['nHorario']);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mostrarFormulario();
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  void _mostrarFormulario({Map<String, dynamic>? horario}) {
    bool esEditar = horario != null;
    if (esEditar) {
      _profesorSeleccionado = horario['nProfesor'];
      _materiaSeleccionada = horario['nMateria'];
      _horaController.text = horario['hora'];
      _edificioController.text = horario['edificio'];
      _salonController.text = horario['salon'];
    } else {
      _profesorSeleccionado = null;
      _materiaSeleccionada = null;
      _horaController.clear();
      _edificioController.clear();
      _salonController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(esEditar ? 'Editar Horario' : 'Nuevo Horario',
                        style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _profesorSeleccionado,
                      hint: const Text('Selecciona Profesor'),
                      isExpanded: true,
                      items: _listaProfesores.map((Profesor p) {
                        return DropdownMenuItem<String>(
                          value: p.nProfesor,
                          child: Text(p.nombre, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setModalState(() {
                          _profesorSeleccionado = newValue;
                        });
                      },
                      validator: (value) => value == null ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _materiaSeleccionada,
                      hint: const Text('Selecciona Materia'),
                      isExpanded: true,
                      items: _listaMaterias.map((Materia m) {
                        return DropdownMenuItem<String>(
                          value: m.nMateria,
                          child: Text(m.nMateria ?? 'Materia sin nombre', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setModalState(() {
                          _materiaSeleccionada = newValue;
                        });
                      },
                      validator: (value) => value == null ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _horaController,
                      decoration: const InputDecoration(labelText: 'Hora (Ej: 08:00)'),
                      validator: (value) => (value == null || value.isEmpty) ? 'Campo requerido' : null,
                    ),
                    TextFormField(
                      controller: _edificioController,
                      decoration: const InputDecoration(labelText: 'Edificio'),
                      validator: (value) => (value == null || value.isEmpty) ? 'Campo requerido' : null,
                    ),
                    TextFormField(
                      controller: _salonController,
                      decoration: const InputDecoration(labelText: 'Salón'),
                      validator: (value) => (value == null || value.isEmpty) ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      child: Text(esEditar ? 'Actualizar' : 'Guardar'),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _guardarHorario(
                              esEditar: esEditar,
                              nHorario: esEditar ? horario['nHorario'] : null
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  void _guardarHorario({required bool esEditar, int? nHorario}) async {
    final horario = Horario(
      nHorario: nHorario,
      nProfesor: _profesorSeleccionado!,
      nMateria: _materiaSeleccionada!,
      hora: _horaController.text,
      edificio: _edificioController.text,
      salon: _salonController.text,
    );

    try {
      if (esEditar) {
        await DB.actualizarHorario(horario);
      } else {
        await DB.insertarHorario(horario);
      }

      Navigator.of(context).pop();
      _actualizarListaHorarios();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(esEditar ? 'Horario actualizado' : 'Horario guardado'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _eliminarHorario(int nHorario) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este horario? Esto eliminará sus asistencias asociadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await DB.eliminarHorario(nHorario);
                _actualizarListaHorarios();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Horario eliminado'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error al eliminar: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}