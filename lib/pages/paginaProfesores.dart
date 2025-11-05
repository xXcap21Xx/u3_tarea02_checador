import 'package:flutter/material.dart';
import 'package:u3_tarea02_checador/models/modeloProfesor.dart';
import 'package:u3_tarea02_checador/basedatos.dart';

class paginaProfesores extends StatefulWidget {
  const paginaProfesores({Key? key}) : super(key: key);

  @override
  State<paginaProfesores> createState() => _paginaProfesoresState();
}

class _paginaProfesoresState extends State<paginaProfesores> {
  late Future<List<Profesor>> _listaProfesores;

  final _nProfesorController = TextEditingController();
  final _nombreController = TextEditingController();
  final _carreraController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _actualizarLista();
  }

  void _actualizarLista() {
    setState(() {
      _listaProfesores = DB.mostrarProfesores();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Profesor>>(
        future: _listaProfesores,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay profesores registrados.'));
          }
          final profesores = snapshot.data!;
          return ListView.builder(
            itemCount: profesores.length,
            itemBuilder: (context, index) {
              final profesor = profesores[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(profesor.nombre),
                  subtitle: Text("${profesor.nProfesor} - ${profesor.carrera}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          _mostrarFormulario(profesor: profesor);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _eliminarProfesor(profesor.nProfesor);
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

  void _mostrarFormulario({Profesor? profesor}) {
    bool esEditar = profesor != null;
    if (esEditar) {
      _nProfesorController.text = profesor.nProfesor;
      _nombreController.text = profesor.nombre;
      _carreraController.text = profesor.carrera;
    } else {
      _nProfesorController.clear();
      _nombreController.clear();
      _carreraController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(esEditar ? 'Editar Profesor' : 'Nuevo Profesor',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _nProfesorController,
                readOnly: esEditar,
                decoration: const InputDecoration(
                  labelText: 'Número de Profesor',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _carreraController,
                decoration: const InputDecoration(
                  labelText: 'Carrera',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                child: Text(esEditar ? 'Actualizar' : 'Guardar'),
                onPressed: () {
                  _guardarProfesor(esEditar: esEditar);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _guardarProfesor({required bool esEditar}) async {
    final profesor = Profesor(
      nProfesor: _nProfesorController.text,
      nombre: _nombreController.text,
      carrera: _carreraController.text,
    );

    try {
      if (esEditar) {
        await DB.actualizarProfesor(profesor);
      } else {
        await DB.insertarProfesor(profesor);
      }

      Navigator.of(context).pop();
      _actualizarLista();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(esEditar ? 'Profesor actualizado' : 'Profesor guardado'),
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

  void _eliminarProfesor(String nProfesor) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar a este profesor? Esto eliminará sus horarios y asistencias asociadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await DB.eliminarProfesor(nProfesor);
                _actualizarLista();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profesor eliminado'),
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